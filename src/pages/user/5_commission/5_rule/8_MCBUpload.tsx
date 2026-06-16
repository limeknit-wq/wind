import { useState, useCallback, useRef } from 'react';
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
  const [activeTab, setActiveTab] = useState<'upload' | 'search'>('upload');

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

      <div className="tab-bar" style={{ marginBottom: 8 }}>
        <button type="button" className={`tab-item${activeTab === 'upload' ? ' active' : ''}`}
          onClick={() => setActiveTab('upload')}>업로드</button>
        <button type="button" className={`tab-item${activeTab === 'search' ? ' active' : ''}`}
          onClick={() => setActiveTab('search')}>조회</button>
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


      <EmployeeSearchDialog open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => setEmployeeCode(emp.employeeCode)}
        title="사원 선택" />
    </div>
  );
}
