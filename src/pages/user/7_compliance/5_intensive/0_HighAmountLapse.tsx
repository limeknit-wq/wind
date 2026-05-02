import { useState, useEffect, useCallback} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { PROGRESS_STATUS_OPTIONS, YES_NO_OPTIONS, ALL_INSURANCE_OPTIONS, PENALTY_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'checkbox', label: '' },
  { key: 'progressStatus', label: '진행상태' },
  { key: 'FileName', label: '사유서 업로드' },
  { key: 'rMSGrade', label: 'RMS등급' },
  { key: 'PreviousMonthMaintenanceYn', label: '직전월고액미유지건여부' },
  { key: 'previousMonthMaintenanceYn', label: '직전월고액미유지여부' },
  { key: 'ContractYn', label: '사업단' },
  { key: 'Yn', label: '지점' },
  { key: 'relatedEmployeeCode', label: '사원코드' },
  { key: 'registerEmployeeCode', label: '사원명' },
  { key: 'baseMonth', label: '입사일' },
  { key: 'colUnnamed', label: '퇴사일' },
  { key: 'insuranceCompanyCode', label: '보험사' },
  { key: 'policyNumber', label: '증권번호' },
  { key: 'ContractStatus', label: '생손보구분' },
  { key: 'ExtractionResult', label: '중분류' },
  { key: 'colUnnamed2', label: '보험료' },
  { key: 'ContractYn2', label: '회차' },
];

export default function HighAmountLapse() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [activeTab, setActiveTab] = useState<'고액계약' | '사유서 업로드 다운로드'>('고액계약');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [progressStatus, setProgressStatus] = useState('');
  const [interestContractYn, setInterestContractYn] = useState('');
  const [hrCautionYn, setHrCautionYn] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');
  const [reasonDocYn, setReasonDocYn] = useState('');
  const [selfContractYn, setSelfContractYn] = useState('');
  const [penalty, setPenalty] = useState('');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getHighAmountLapse({
      storeCode: getStoreCode(orgValues),
        progressStatus: progressStatus || undefined,
        page: fetchPage ?? page,
        size: 20,
      });
      const result = res.data as any;
      const content = result?.content ?? [];
      setData(content);
      setTotalCount(result?.totalElements ?? content.length);
      setTotalPages(result?.totalPages ?? 1);
    } catch {
      setData([]);
      setTotalCount(0);
      setTotalPages(0);
    }
  }, [page, progressStatus]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };
  const handleExtract = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="기준년월" />
          <button type="button" className="btn btn-sm btn-outline-primary" onClick={handleExtract}>
            고액미유지건 추출
          </button>
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="소멸조회" />
          <SelectFilter label="진행상태" options={PROGRESS_STATUS_OPTIONS} value={progressStatus} onChange={setProgressStatus} />
          <SearchInput placeholder="관련임직원" />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="관심계약 등록여부" options={YES_NO_OPTIONS} value={interestContractYn} onChange={setInterestContractYn} />
          <SelectFilter label="인사유의자 등록여부" options={YES_NO_OPTIONS} value={hrCautionYn} onChange={setHrCautionYn} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} value={insuranceCompany} onChange={setInsuranceCompany} />
          <SelectFilter label="사유서" options={YES_NO_OPTIONS} value={reasonDocYn} onChange={setReasonDocYn} />
          <SelectFilter label="사업단 자기계약" options={YES_NO_OPTIONS} value={selfContractYn} onChange={setSelfContractYn} />
          <SelectFilter label="패널터" options={PENALTY_OPTIONS} value={penalty} onChange={setPenalty} />
        </FilterRow>
      </FilterArea>

      <div className="toggle-tabs">
        <button
          type="button"
          className={`btn btn-sm ${activeTab === '고액계약' ? 'btn-primary' : 'btn-outline-secondary'}`}
          onClick={() => setActiveTab('고액계약')}
        >
          고액계약
        </button>
        <button
          type="button"
          className={`btn btn-sm ${activeTab === '사유서 업로드 다운로드' ? 'btn-primary' : 'btn-outline-secondary'}`}
          onClick={() => setActiveTab('사유서 업로드 다운로드')}
        >
          사유서 업로드 다운로드
        </button>
      </div>

      {activeTab === '고액계약' && (
        <DataTable columns={columns} data={data} title="고액계약미유지" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />
      )}
      {activeTab === '사유서 업로드 다운로드' && (
        <div className="card">
          <div className="card-body">
            <h6>사유서 업로드 다운로드</h6>
            <div className="page-actions" style={{ justifyContent: 'flex-start', marginTop: 12, marginBottom: 0 }}>
              <button type="button" className="btn btn-sm btn-outline-primary">사유서 업로드</button>
              <button type="button" className="btn btn-sm btn-outline-primary">사유서 다운로드</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
