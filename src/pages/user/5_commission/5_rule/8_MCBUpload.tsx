import { useState, useCallback, useRef, useEffect } from 'react';
import { commissionApi } from '../../../../api/5_commission';
import { commonApi } from '../../../../api/common';
import { loadingStore } from '../../../../store/loadingStore';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  MonthFilter,
  RadioFilter,
  SearchInput,
} from '../../../../components/shared/FilterField';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import { identifyInsurance, arrayBufferToFile } from '../../../../commission-cal/fileUtils';
import type { WorkerResponse } from '../../../../commission-cal/types';

function startProgressPolling(uploadId: string, label?: string) {
  const interval = setInterval(async () => {
    try {
      const res = await commonApi.getUploadProgress(uploadId);
      const d = res.data;
      if (d.active) {
        loadingStore.setProgress({ current: d.current, total: d.total, label });
      }
    } catch { /* 폴링 실패 무시 */ }
  }, 500);
  return () => {
    clearInterval(interval);
    loadingStore.clearProgress();
  };
}

const columns = [
  { key: 'closing', label: '마감월', width: 60 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 90 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 110 },
  { key: 'contractDate', label: '계약일자', width: 75 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'premium', label: '보험료', width: 80, align: 'right' as const },
  { key: 'convertedPremium', label: '환산보험료', width: 80, align: 'right' as const },
  { key: 'paymentInstallment', label: '지급회차', width: 60 },
  { key: 'paidCommission', label: '지급수수료', width: 85, align: 'right' as const },
  { key: 'businessUnitCodeCode', label: '사업단장코드', width: 85 },
  { key: 'businessUnitCodeCommission', label: '사업단장수수료', width: 90, align: 'right' as const },
  { key: 'branchManagerCode', label: '지사장코드', width: 80 },
  { key: 'branchManagerCommission', label: '지사장수수료', width: 85, align: 'right' as const },
  { key: 'subBranchCodeCode', label: '지점장코드', width: 80 },
  { key: 'subBranchCodeCommission', label: '지점장수수료', width: 85, align: 'right' as const },
  { key: 'teamCode', label: '팀장코드', width: 70 },
  { key: 'teamCommission', label: '팀장수수료', width: 80, align: 'right' as const },
  { key: 'contractorName', label: '계약자명', width: 80 },
  { key: 'productCategory', label: '상품종류', width: 80 },
  { key: 'contractStatus', label: '계약상태', width: 65 },
  { key: 'category', label: '구분', width: 55 },
  { key: 'remarks', label: '비고', width: 120 },
  { key: 'registrar', label: '등록자', width: 70 },
];

function getLastMonth(): string {
  const d = new Date();
  d.setMonth(d.getMonth() - 1);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
}

export default function MCBUpload() {
  const [activeTab, setActiveTab] = useState<'upload' | 'search' | 'sichaek'>('upload');

  /* 업로드 탭 */
  const [uploadMonth, setUploadMonth] = useState(getLastMonth);
  const [uploadSelection, setUploadSelection] = useState('신규');
  const [uploading, setUploading] = useState(false);
  const fileInputRef = useRef<HTMLInputElement>(null);

  /* 조회 탭 */
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [searchMonth, setSearchMonth] = useState(getLastMonth);
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  /* 시책등록 탭 */
  const [sichaekMonth, setSichaekMonth] = useState(getLastMonth);
  const [sichaekFiles, setSichaekFiles] = useState<File[]>([]);
  const [processing, setProcessing] = useState(false);
  const [sichaekResults, setSichaekResults] = useState<{ name: string; count: number; status: string }[]>([]);
  const [sichaekLogs, setSichaekLogs] = useState<{ time: string; level: string; message: string }[]>([]);
  const [dragging, setDragging] = useState(false);
  const sichaekInputRef = useRef<HTMLInputElement>(null);
  const logEndRef = useRef<HTMLDivElement>(null);
  const dragCounter = useRef(0);

  const addLog = useCallback((level: string, message: string) => {
    const now = new Date();
    const time = `${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}:${String(now.getSeconds()).padStart(2, '0')}`;
    setSichaekLogs(prev => [...prev, { time, level, message }]);
  }, []);

  useEffect(() => {
    logEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [sichaekLogs]);

  const handleMonthQuick = (type: string, setter: (v: string) => void) => {
    const d = new Date();
    const fmt = (dt: Date) => `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, '0')}`;
    if (type === '당월') setter(fmt(d));
    else if (type === '전월') { d.setMonth(d.getMonth() - 1); setter(fmt(d)); }
    else if (type === '전전월') { d.setMonth(d.getMonth() - 2); setter(fmt(d)); }
  };

  const handleUploadClick = () => {
    if (!uploadMonth) { alert('업적년월을 선택하세요.'); return; }
    fileInputRef.current?.click();
  };

  const handleFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = e.target.files;
    if (!files || files.length === 0) return;

    for (const file of Array.from(files)) {
      const ext = file.name.split('.').pop()?.toLowerCase();
      if (ext !== 'xlsx' && ext !== 'xls') {
        alert(`엑셀 파일(.xlsx, .xls, .xlsb)만 업로드 가능합니다: ${file.name}`);
        e.target.value = '';
        return;
      }
    }

    const applyMonth = uploadMonth.replace('-', '');
    const fileNames = Array.from(files).map(f => f.name).join('\n  ');
    const confirmMsg = files.length === 1
      ? (uploadSelection === '신규'
        ? `${uploadMonth} 기존 데이터를 삭제하고 신규 업로드합니다.\n계속하시겠습니까?`
        : `${uploadMonth} 기존 데이터에 추가 업로드합니다.\n계속하시겠습니까?`)
      : `${files.length}개 파일 업로드\n업적년월: ${uploadMonth}\n\n파일:\n  ${fileNames}\n\n첫 번째 파일은 ${uploadSelection === '신규' ? '기존 삭제 후 신규' : '추가'}, 나머지는 추가 업로드합니다.\n계속하시겠습니까?`;

    if (!confirm(confirmMsg)) {
      e.target.value = '';
      return;
    }

    setUploading(true);
    const results: string[] = [];
    let totalSuccess = 0;

    for (let i = 0; i < files.length; i++) {
      const file = files[i];
      const uploadId = crypto.randomUUID();
      const formData = new FormData();
      formData.append('file', file);
      formData.append('applyMonth', applyMonth);
      formData.append('uploadType', i === 0 ? uploadSelection : '추가');
      formData.append('uploadId', uploadId);

      const stopPolling = startProgressPolling(uploadId, `${file.name} 업로드`);
      try {
        const res = await commissionApi.uploadMaintenanceExcel(formData);
        const d = res.data;
        if (d.result) {
          totalSuccess += d.successCount || 0;
          results.push(`${file.name}: ${d.successCount}건 성공`);
        } else {
          results.push(`${file.name}: 실패 - ${d.message || '알 수 없는 오류'}`);
        }
      } catch (err: any) {
        results.push(`${file.name}: 실패 - ${err?.response?.data?.message || err?.message || '서버 오류'}`);
      } finally {
        stopPolling();
      }
    }

    alert(`업로드 완료 (총 ${totalSuccess.toLocaleString()}건)\n\n${results.join('\n')}`);

    setSearchMonth(uploadMonth);
    setActiveTab('search');
    fetchSearch(applyMonth);

    setUploading(false);
    e.target.value = '';
  };

  const fetchSearch = useCallback(async (monthOverride?: string) => {
    try {
      const month = monthOverride || (searchMonth ? searchMonth.replace('-', '') : undefined);
      const res = await commissionApi.getMaintenanceUploadTest({
        applyMonth: month,
        employeeCode: employeeCode || undefined,
      });
      const d = res.data as any;
      const items = d?.content ?? [];
      setData(items);
      setTotalCount(d?.totalElements ?? items.length);
    } catch (e) {
      console.error('기유지지급액 조회 실패', e);
    }
  }, [searchMonth, employeeCode]);

  const handleBulkDelete = async () => {
    if (!window.confirm('TEST_수수료기유지지급액업로드 테이블의 모든 데이터가 삭제됩니다.\n계속하시겠습니까?')) return;
    try {
      const res = await commissionApi.bulkDeleteMaintenance();
      const d = res.data as any;
      alert(d?.message || '삭제 완료');
      fetchSearch();
    } catch (err: any) {
      alert('삭제 실패: ' + (err?.response?.data?.message || err?.message || '서버 오류'));
    }
  };

  /* ── 시책등록 핸들러 ── */

  const addSichaekFiles = useCallback((fileList: File[]) => {
    const validFiles = fileList.filter(f => {
      const ext = f.name.split('.').pop()?.toLowerCase();
      return ext === 'xlsx' || ext === 'xls' || ext === 'xlsb';
    });
    if (validFiles.length === 0) {
      alert('엑셀 파일(.xlsx, .xls, .xlsb)만 업로드 가능합니다.');
      return;
    }
    if (validFiles.length < fileList.length) {
      alert(`엑셀 파일이 아닌 ${fileList.length - validFiles.length}개 파일은 제외되었습니다.`);
    }
    setSichaekFiles(prev => {
      const existingNames = new Set(prev.map(f => f.name));
      const newFiles = validFiles.filter(f => !existingNames.has(f.name));
      return [...prev, ...newFiles];
    });
  }, []);

  const handleSichaekFilesChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = e.target.files;
    if (!files || files.length === 0) return;
    addSichaekFiles(Array.from(files));
    e.target.value = '';
  };

  const handleDragEnter = useCallback((e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
    dragCounter.current++;
    setDragging(true);
  }, []);

  const handleDragLeave = useCallback((e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
    dragCounter.current--;
    if (dragCounter.current === 0) setDragging(false);
  }, []);

  const handleDragOver = useCallback((e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
  }, []);

  const handleDrop = useCallback((e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
    dragCounter.current = 0;
    setDragging(false);
    if (processing) return;
    const files = Array.from(e.dataTransfer.files);
    if (files.length > 0) addSichaekFiles(files);
  }, [processing, addSichaekFiles]);

  const removeSichaekFile = useCallback((index: number) => {
    setSichaekFiles(prev => prev.filter((_, i) => i !== index));
  }, []);

  const handleSichaekProcess = async () => {
    if (!sichaekMonth) { alert('업적년월을 선택하세요.'); return; }
    if (sichaekFiles.length === 0) { alert('시상 데이터 파일을 선택하세요.'); return; }

    const matched = sichaekFiles.filter(f => identifyInsurance(f.name));
    if (matched.length === 0) { alert('매칭되는 보험사 파일이 없습니다.'); return; }

    if (!confirm(`${matched.length}개 보험사 파일을 처리하고 서버에 업로드합니다.\n계속하시겠습니까?`)) return;

    setProcessing(true);
    setSichaekResults([]);
    setSichaekLogs([]);
    loadingStore.setProgress({ current: 0, total: matched.length, label: '시책 처리 준비 중...' });

    try {
      // 파일을 ArrayBuffer로 변환
      const fileBuffers = await Promise.all(
        matched.map(async f => ({
          name: f.name,
          buffer: await f.arrayBuffer(),
        })),
      );

      // CPU 코어 수 기반 Worker 풀 (최소 2, 최대 8)
      const poolSize = Math.min(
        Math.max(navigator.hardwareConcurrency || 4, 2),
        8,
        fileBuffers.length,
      );
      addLog('info', `총 ${fileBuffers.length}개 파일 처리 시작 (Worker ${poolSize}개 병렬)`);

      // 파일을 Worker 수만큼 청크로 분배
      const chunks: typeof fileBuffers[] = Array.from({ length: poolSize }, () => []);
      fileBuffers.forEach((f, i) => chunks[i % poolSize].push(f));

      // 완료 카운터 (progress 표시용)
      let doneCount = 0;

      // Worker 병렬 실행
      const workerPromises = chunks
        .filter(chunk => chunk.length > 0)
        .map(chunk => {
          const w = new Worker(
            new URL('../../../../commission-cal/worker.ts', import.meta.url),
            { type: 'module' },
          );
          return new Promise<NonNullable<WorkerResponse['results']>>((resolve, reject) => {
            w.onmessage = (e: MessageEvent<WorkerResponse>) => {
              const msg = e.data;
              if (msg.type === 'log') {
                addLog(msg.logLevel || 'info', msg.message || '');
              } else if (msg.type === 'progress') {
                doneCount++;
                loadingStore.setProgress({
                  current: doneCount,
                  total: fileBuffers.length,
                  label: msg.label,
                });
              } else if (msg.type === 'result') {
                w.terminate();
                resolve(msg.results ?? []);
              } else if (msg.type === 'error') {
                w.terminate();
                reject(new Error(msg.error));
              }
            };
            w.onerror = (err) => { w.terminate(); reject(new Error(err.message)); };

            const transferable = chunk.map(f => f.buffer);
            w.postMessage({ type: 'process', files: chunk }, transferable);
          });
        });

      const chunkResults = await Promise.all(workerPromises);
      const workerResult = chunkResults.flat();

      // 모든 보험사 결과를 하나의 Excel 파일로 합쳐서 다운로드 (동적 import)
      const XLSXMerge = await import('xlsx');
      const mergedWb = XLSXMerge.utils.book_new();
      let allDataRows: any[][] = [];
      let headerRow: any[] | null = null;

      for (const r of workerResult) {
        const wb = XLSXMerge.read(new Uint8Array(r.buffer), { type: 'array' });
        const ws = wb.Sheets[wb.SheetNames[0]];
        if (!ws) continue;
        const rows = XLSXMerge.utils.sheet_to_json<any[]>(ws, { header: 1, defval: null });
        if (rows.length === 0) continue;
        if (!headerRow) {
          headerRow = rows[0];
        }
        allDataRows = allDataRows.concat(rows.slice(1));
      }

      if (headerRow) {
        const mergedData = [headerRow, ...allDataRows];
        const mergedWs = XLSXMerge.utils.aoa_to_sheet(mergedData);
        XLSXMerge.utils.book_append_sheet(mergedWb, mergedWs, '기유지수수료업로드');
        const outBuf = XLSXMerge.write(mergedWb, { type: 'array', bookType: 'xlsx' }) as ArrayBuffer;
        const blob = new Blob([outBuf], {
          type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        });
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = `output_시책_전체_${sichaekMonth.replace('-', '')}.xlsx`;
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(url);
        addLog('info', `전체 통합 파일 다운로드 완료 (${allDataRows.length}건)`);
      }

      // 결과를 서버에 업로드
      const applyMonth = sichaekMonth.replace('-', '');
      const uploadResults: { name: string; count: number; status: string }[] = [];
      let totalSuccess = 0;

      addLog('info', `서버 업로드 시작 (${workerResult.length}개 보험사)`);

      for (let i = 0; i < workerResult.length; i++) {
        const r = workerResult[i];
        loadingStore.setProgress({
          current: i,
          total: workerResult.length,
          label: `서버 업로드: ${r.insuranceName}`,
        });

        addLog('info', `[${r.insuranceName}] 서버 업로드 중...`);

        const file = arrayBufferToFile(r.buffer, r.fileName);
        const uploadId = crypto.randomUUID();
        const formData = new FormData();
        formData.append('file', file);
        formData.append('applyMonth', applyMonth);
        formData.append('uploadType', i === 0 ? '신규' : '추가');
        formData.append('uploadId', uploadId);

        try {
          const res = await commissionApi.uploadSichaekExcel(formData);
          const d = res.data;
          if (d.result) {
            totalSuccess += d.successCount || 0;
            uploadResults.push({ name: r.insuranceName, count: r.rowCount, status: `${d.successCount}건 업로드` });
            addLog('success', `[${r.insuranceName}] 업로드 완료 — ${d.successCount}건`);
          } else {
            uploadResults.push({ name: r.insuranceName, count: r.rowCount, status: `실패: ${d.message || '알 수 없는 오류'}` });
            addLog('error', `[${r.insuranceName}] 업로드 실패: ${d.message || '알 수 없는 오류'}`);
          }
        } catch (err: any) {
          const errMsg = err?.response?.data?.message || err?.message || '서버 오류';
          uploadResults.push({ name: r.insuranceName, count: r.rowCount, status: `실패: ${errMsg}` });
          addLog('error', `[${r.insuranceName}] 업로드 실패: ${errMsg}`);
        }
      }

      loadingStore.clearProgress();
      setSichaekResults(uploadResults);
      addLog('info', `전체 완료: ${workerResult.length}개 보험사, 총 ${totalSuccess.toLocaleString()}건 업로드`);
      alert(`시책 처리 완료\n처리 보험사: ${workerResult.length}개\n총 업로드: ${totalSuccess.toLocaleString()}건`);

      setSearchMonth(sichaekMonth);
    } catch (err: any) {
      loadingStore.clearProgress();
      alert(`시책 처리 실패: ${err?.message || '알 수 없는 오류'}`);
    } finally {
      setProcessing(false);
    }
  };

  return (
    <div className="page-content">
      <input
        ref={fileInputRef}
        type="file"
        accept=".xlsx,.xls,.xlsb"
        multiple
        style={{ display: 'none' }}
        onChange={handleFileChange}
      />
      <input
        ref={sichaekInputRef}
        type="file"
        accept=".xlsx,.xls,.xlsb"
        multiple
        style={{ display: 'none' }}
        onChange={handleSichaekFilesChange}
      />

      <div className="tab-bar" style={{ marginBottom: 8 }}>
        <button type="button" className={`tab-item${activeTab === 'upload' ? ' active' : ''}`}
          onClick={() => setActiveTab('upload')}>업로드</button>
        <button type="button" className={`tab-item${activeTab === 'search' ? ' active' : ''}`}
          onClick={() => setActiveTab('search')}>조회</button>
        <button type="button" className={`tab-item${activeTab === 'sichaek' ? ' active' : ''}`}
          onClick={() => setActiveTab('sichaek')}>시책등록</button>
      </div>

      {activeTab === 'upload' && (
        <>
          <FilterArea onSearch={() => {}}>
            <FilterRow>
              <MonthFilter label="·업적년월" value={uploadMonth} onChange={setUploadMonth} />
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월', setUploadMonth)}>당월</button>
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월', setUploadMonth)}>전월</button>
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월', setUploadMonth)}>전전월</button>
              <RadioFilter label="·선택" name="uploadSelection" value={uploadSelection}
                onChange={setUploadSelection}
                options={[{ label: '신규', value: '신규' }, { label: '추가', value: '추가' }]} />
            </FilterRow>
          </FilterArea>

          <div style={{ display: 'flex', gap: 8, margin: '8px 0' }}>
            <button type="button" className="btn btn-sm btn-primary"
              onClick={handleUploadClick} disabled={uploading}>
              {uploading ? '업로드 중...' : '엑셀자료 업로드'}
            </button>
            <button type="button" className="btn btn-sm btn-outline">엑셀양식 다운로드</button>
          </div>
          <div style={{ fontSize: 12, color: '#cc0000', margin: '4px 0 8px' }}>
            ※ 신규 선택 시 해당 월의 기존 데이터가 삭제됩니다. 여러 파일 동시 선택 시 첫 번째만 신규, 나머지는 추가 업로드됩니다.
          </div>
        </>
      )}

      {activeTab === 'search' && (
        <>
          <FilterArea onSearch={() => fetchSearch()}>
            <FilterRow>
              <MonthFilter label="·업적년월" value={searchMonth} onChange={setSearchMonth} />
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월', setSearchMonth)}>당월</button>
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월', setSearchMonth)}>전월</button>
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월', setSearchMonth)}>전전월</button>
              <span className="filter-label">·사원</span>
              <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드"
                onSearch={() => setEmployeeDialogOpen(true)} />
            </FilterRow>
          </FilterArea>

          <BasicTable columns={columns} data={data} totalCount={totalCount}
            title="TEST_수수료기유지지급액업로드" pageSize={100} />

          <div style={{ marginTop: 8, display: 'flex', alignItems: 'center', gap: 8 }}>
            <button type="button" className="btn btn-sm" onClick={handleBulkDelete}
              style={{ fontSize: 12, backgroundColor: '#dc2626', color: '#fff', border: 'none', padding: '4px 12px', borderRadius: 3, cursor: 'pointer' }}>
              일괄삭제
            </button>
            <span style={{ fontSize: 11, color: '#888' }}>TEST_수수료기유지지급액업로드 전체 삭제</span>
          </div>
        </>
      )}

      {activeTab === 'sichaek' && (
        <>
          <FilterArea onSearch={() => {}}>
            <FilterRow>
              <MonthFilter label="·업적년월" value={sichaekMonth} onChange={setSichaekMonth} />
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월', setSichaekMonth)}>당월</button>
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월', setSichaekMonth)}>전월</button>
              <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월', setSichaekMonth)}>전전월</button>
            </FilterRow>
          </FilterArea>

          {/* 드래그앤드롭 영역 */}
          <div
            onDragEnter={handleDragEnter}
            onDragLeave={handleDragLeave}
            onDragOver={handleDragOver}
            onDrop={handleDrop}
            onClick={() => !processing && sichaekInputRef.current?.click()}
            style={{
              margin: '8px 0',
              border: `2px dashed ${dragging ? 'var(--accent, #2563eb)' : 'var(--border-color, #ccc)'}`,
              borderRadius: 6,
              padding: sichaekFiles.length > 0 ? '12px 16px' : '32px 16px',
              textAlign: 'center',
              backgroundColor: dragging ? 'rgba(37, 99, 235, 0.05)' : 'var(--bg-secondary, #fafafa)',
              cursor: processing ? 'not-allowed' : 'pointer',
              transition: 'border-color 0.2s, background-color 0.2s',
              opacity: processing ? 0.6 : 1,
            }}
          >
            {sichaekFiles.length === 0 ? (
              <div>
                <div style={{ fontSize: 13, color: 'var(--text-muted, #888)', marginBottom: 4 }}>
                  보험사별 시상 데이터 엑셀 파일을 여기에 드래그하거나 클릭하여 선택
                </div>
                <div style={{ fontSize: 11, color: 'var(--text-muted, #aaa)' }}>
                  .xlsx, .xls, .xlsb 파일 (복수 선택 가능)
                </div>
              </div>
            ) : (
              <div onClick={(e) => e.stopPropagation()}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 6 }}>
                  <span style={{ fontSize: 12, fontWeight: 600 }}>{sichaekFiles.length}개 파일</span>
                  <div style={{ display: 'flex', gap: 6 }}>
                    <button type="button" className="btn btn-sm"
                      onClick={() => sichaekInputRef.current?.click()}
                      disabled={processing}
                      style={{ fontSize: 11, padding: '2px 8px' }}>
                      추가
                    </button>
                    <button type="button" className="btn btn-sm"
                      onClick={() => setSichaekFiles([])}
                      disabled={processing}
                      style={{ fontSize: 11, padding: '2px 8px' }}>
                      전체삭제
                    </button>
                  </div>
                </div>
                <div style={{ textAlign: 'left', maxHeight: 160, overflowY: 'auto' }}>
                  {sichaekFiles.map((f, i) => {
                    const matched = identifyInsurance(f.name);
                    return (
                      <div key={i} style={{ fontSize: 12, marginBottom: 2, display: 'flex', alignItems: 'center', gap: 4 }}>
                        {matched
                          ? <span style={{ color: 'var(--accent)', whiteSpace: 'nowrap' }}>[{matched.name}]</span>
                          : <span style={{ color: '#cc0000', whiteSpace: 'nowrap' }}>[매칭실패]</span>
                        }
                        <span style={{ color: 'var(--text-muted)', flex: 1, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{f.name}</span>
                        {!processing && (
                          <button type="button"
                            onClick={() => removeSichaekFile(i)}
                            style={{ background: 'none', border: 'none', color: '#999', cursor: 'pointer', padding: '0 2px', fontSize: 14, lineHeight: 1 }}
                            title="제거">
                            x
                          </button>
                        )}
                      </div>
                    );
                  })}
                </div>
              </div>
            )}
          </div>

          <div style={{ display: 'flex', gap: 8, margin: '4px 0 8px' }}>
            <button type="button" className="btn btn-sm btn-primary"
              onClick={handleSichaekProcess}
              disabled={processing || sichaekFiles.length === 0}>
              {processing ? '처리 중...' : '시책 처리 시작'}
            </button>
          </div>

          {/* 처리 로그 */}
          {sichaekLogs.length > 0 && (
            <div style={{
              marginTop: 8,
              border: '1px solid var(--border-color, #ddd)',
              borderRadius: 4,
              backgroundColor: '#1e1e1e',
              maxHeight: 240,
              overflowY: 'auto',
              padding: '8px 12px',
              fontFamily: 'monospace',
              fontSize: 12,
              lineHeight: 1.6,
            }}>
              {sichaekLogs.map((log, i) => (
                <div key={i} style={{
                  color: log.level === 'success' ? '#4ec969'
                    : log.level === 'error' ? '#f47067'
                    : log.level === 'warn' ? '#e09b13'
                    : '#ccc',
                }}>
                  <span style={{ color: '#666' }}>{log.time}</span>{' '}
                  {log.message}
                </div>
              ))}
              <div ref={logEndRef} />
            </div>
          )}

          {/* 처리 결과 */}
          {sichaekResults.length > 0 && (
            <div style={{ marginTop: 8 }}>
              <div style={{ fontSize: 13, fontWeight: 600, marginBottom: 4 }}>처리 결과</div>
              <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 12 }}>
                <thead>
                  <tr style={{ backgroundColor: 'var(--bg-secondary, #f5f5f5)' }}>
                    <th style={{ padding: '4px 8px', textAlign: 'left', borderBottom: '1px solid var(--border-color, #ddd)' }}>보험사</th>
                    <th style={{ padding: '4px 8px', textAlign: 'right', borderBottom: '1px solid var(--border-color, #ddd)' }}>추출 건수</th>
                    <th style={{ padding: '4px 8px', textAlign: 'left', borderBottom: '1px solid var(--border-color, #ddd)' }}>업로드 상태</th>
                  </tr>
                </thead>
                <tbody>
                  {sichaekResults.map((r, i) => (
                    <tr key={i}>
                      <td style={{ padding: '4px 8px', borderBottom: '1px solid var(--border-color, #eee)' }}>{r.name}</td>
                      <td style={{ padding: '4px 8px', textAlign: 'right', borderBottom: '1px solid var(--border-color, #eee)' }}>{r.count.toLocaleString()}</td>
                      <td style={{ padding: '4px 8px', borderBottom: '1px solid var(--border-color, #eee)', color: r.status.startsWith('실패') ? '#cc0000' : 'inherit' }}>{r.status}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </>
      )}

      <EmployeeSearchDialog open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => setEmployeeCode(emp.employeeCode)}
        title="사원 선택" />
    </div>
  );
}
