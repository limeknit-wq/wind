import { useState, useCallback, useRef, useEffect } from 'react';
import { commissionApi } from '../../../../api/5_commission';
import { loadingStore } from '../../../../store/loadingStore';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { MonthFilter } from '../../../../components/shared/FilterField';
import { identifyInsurance, arrayBufferToFile } from '../../../../commission-cal/fileUtils';
import type { WorkerResponse } from '../../../../commission-cal/types';

function getLastMonth(): string {
  const d = new Date();
  d.setMonth(d.getMonth() - 1);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
}

/* 조회 그리드 컬럼 — 계약관리수수료지급액업로드(MCB) 화면과 동일 형식 */
const SICHAEK_COLUMNS = [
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

/**
 * 시책등록 — 보험사별 시상 데이터 엑셀을 드래그앤드롭으로 등록.
 * (구 계약관리수수료지급액업로드(MCB) 화면의 '시책등록' 탭을 분리)
 * Web Worker 병렬 파싱 → 통합 엑셀 다운로드 → 서버 업로드(uploadSichaekExcel).
 */
export default function SichaekRegister() {
  const [sichaekMonth, setSichaekMonth] = useState(getLastMonth);
  const [sichaekFiles, setSichaekFiles] = useState<File[]>([]);
  const [processing, setProcessing] = useState(false);
  const [sichaekLogs, setSichaekLogs] = useState<{ time: string; level: string; message: string }[]>([]);
  const [dragging, setDragging] = useState(false);
  const sichaekInputRef = useRef<HTMLInputElement>(null);
  const logEndRef = useRef<HTMLDivElement>(null);
  const dragCounter = useRef(0);

  /* 조회/등록 화면 상태 */
  const [showRegister, setShowRegister] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const addLog = useCallback((level: string, message: string) => {
    const now = new Date();
    const time = `${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}:${String(now.getSeconds()).padStart(2, '0')}`;
    setSichaekLogs(prev => [...prev, { time, level, message }]);
  }, []);

  useEffect(() => {
    logEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [sichaekLogs]);

  // 시책 등록 데이터 조회 (TEST_수수료기유지지급액업로드_시책)
  const fetchSearch = useCallback(async (monthOverride?: string) => {
    try {
      const month = monthOverride || (sichaekMonth ? sichaekMonth.replace('-', '') : undefined);
      const res = await commissionApi.getSichaekUploadTest({ applyMonth: month });
      const d = res.data as any;
      const items = d?.content ?? d ?? [];
      setData(Array.isArray(items) ? items : []);
      setTotalCount(d?.totalElements ?? (Array.isArray(items) ? items.length : 0));
    } catch (e) {
      console.error('시책 조회 실패', e);
    }
  }, [sichaekMonth]);

  const handleMonthQuick = (type: string) => {
    const d = new Date();
    const fmt = (dt: Date) => `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, '0')}`;
    if (type === '당월') setSichaekMonth(fmt(d));
    else if (type === '전월') { d.setMonth(d.getMonth() - 1); setSichaekMonth(fmt(d)); }
    else if (type === '전전월') { d.setMonth(d.getMonth() - 2); setSichaekMonth(fmt(d)); }
  };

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
    setSichaekLogs([]);
    loadingStore.setProgress({ current: 0, total: matched.length, label: '시책 처리 준비 중...' });

    try {
      // 메모리 보호 + 병렬 처리: 메모리 예산 안에서만 동시 실행.
      // (전체 버퍼 선로딩 + 무제한 8병렬은 대용량 엑셀(수십~수백MB)에서 렌더러 메모리 초과 → 탭 크래시(Aw Snap) 유발)
      // - 대용량(>=35MB)은 단독 처리(다른 작업 종료 후 혼자 실행)
      // - 그 외는 워커 수 한도 + 동시 in-flight 원본합 예산 내에서 병렬
      // - 버퍼는 처리 직전 로드 → transferable 이관 → 워커 즉시 종료로 메모리 해제
      const cores = navigator.hardwareConcurrency || 4;
      const MAX_WORKERS = Math.min(Math.max(cores - 1, 2), 6);
      const LARGE = 35 * 1024 * 1024;
      const BUDGET = 70 * 1024 * 1024;
      addLog('info', `총 ${matched.length}개 파일 처리 시작 (최대 ${MAX_WORKERS} 병렬, 메모리 예산 ${Math.round(BUDGET / 1024 / 1024)}MB, 대용량 단독)`);
      const workerResult: NonNullable<WorkerResponse['results']> = [];

      // 파일 1개 → 워커 1개로 파싱하고 즉시 종료 (메모리 해제)
      const processOne = (f: File) =>
        f.arrayBuffer().then(buffer => new Promise<NonNullable<WorkerResponse['results']>>((resolve, reject) => {
          const w = new Worker(new URL('../../../../commission-cal/worker.ts', import.meta.url), { type: 'module' });
          w.onmessage = (e: MessageEvent<WorkerResponse>) => {
            const msg = e.data;
            if (msg.type === 'log') addLog(msg.logLevel || 'info', msg.message || '');
            else if (msg.type === 'result') { w.terminate(); resolve(msg.results ?? []); }
            else if (msg.type === 'error') { w.terminate(); reject(new Error(msg.error)); }
          };
          w.onerror = (err) => { w.terminate(); reject(new Error(err.message)); };
          w.postMessage({ type: 'process', files: [{ name: f.name, buffer }] }, [buffer]);
        }));

      // 메모리 예산 기반 동시성 스케줄러
      await new Promise<void>((resolveAll, rejectAll) => {
        let idx = 0, inFlight = 0, inFlightBytes = 0, done = 0, failed = false;
        const pump = () => {
          if (failed) return;
          while (idx < matched.length) {
            const f = matched[idx];
            const big = f.size >= LARGE;
            if (big) { if (inFlight > 0) break; }
            else if (inFlight >= MAX_WORKERS || (inFlight > 0 && inFlightBytes + f.size > BUDGET)) break;
            idx++; inFlight++; inFlightBytes += f.size;
            processOne(f)
              .then(res => { workerResult.push(...res); })
              .catch(err => { if (!failed) { failed = true; rejectAll(err); } })
              .finally(() => {
                inFlight--; inFlightBytes -= f.size; done++;
                loadingStore.setProgress({ current: done, total: matched.length, label: `시책 처리 중... (${done}/${matched.length})` });
                if (done === matched.length) resolveAll();
                else pump();
              });
          }
        };
        pump();
      });
      loadingStore.setProgress({ current: matched.length, total: matched.length, label: '통합 파일 생성 중...' });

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
      void uploadResults;
      addLog('info', `전체 완료: ${workerResult.length}개 보험사, 총 ${totalSuccess.toLocaleString()}건 업로드`);
      alert(`시책 처리 완료\n처리 보험사: ${workerResult.length}개\n총 업로드: ${totalSuccess.toLocaleString()}건`);
      // 업로드 완료 → 등록 패널(드래그+로그) 숨기고 방금 등록한 데이터 조회
      setSichaekFiles([]);
      setShowRegister(false);
      await fetchSearch(applyMonth);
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
        ref={sichaekInputRef}
        type="file"
        accept=".xlsx,.xls,.xlsb"
        multiple
        style={{ display: 'none' }}
        onChange={handleSichaekFilesChange}
      />

      <FilterArea
        onSearch={() => fetchSearch()}
        extraButtons={
          <button type="button" className="btn btn-sm btn-primary"
            onClick={() => setShowRegister(v => !v)} disabled={processing}>
            {showRegister ? '등록 닫기' : '등록'}
          </button>
        }
      >
        <FilterRow>
          <MonthFilter label="·업적년월" value={sichaekMonth} onChange={setSichaekMonth} />
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월')}>전전월</button>
        </FilterRow>
      </FilterArea>

      {/* 등록 패널: '등록' 버튼을 눌러야 노출, 업로드 완료 시 자동 숨김 */}
      {showRegister && (
        <div style={{ border: '1px solid var(--border-color, #ddd)', borderRadius: 6, padding: 12, margin: '8px 0', background: 'var(--bg-secondary, #fafafa)' }}>
      {/* 드래그앤드롭 영역 */}
      <div
        onDragEnter={handleDragEnter}
        onDragLeave={handleDragLeave}
        onDragOver={handleDragOver}
        onDrop={handleDrop}
        onClick={() => !processing && sichaekInputRef.current?.click()}
        style={{
          margin: '8px 0',
          border: `2px dashed ${dragging ? 'var(--accent, #FF7033)' : 'var(--border-color, #ccc)'}`,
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

        </div>
      )}

      <BasicTable columns={SICHAEK_COLUMNS} data={data} totalCount={totalCount}
        title="TEST_수수료기유지지급액업로드_시책" pageSize={100} />
    </div>
  );
}
