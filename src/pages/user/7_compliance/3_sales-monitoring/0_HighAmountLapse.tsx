import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, DateRangeFilter, SelectFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';

const PROGRESS_STATUS_OPTIONS = [
  { value: '', label: '전체' },
  { value: '본사승인제외', label: '본사승인제외' },
];

const YES_NO_OPTIONS = [
  { value: '', label: '전체' },
  { value: 'Y', label: 'Y' },
  { value: 'N', label: 'N' },
];

const REGISTRATION_OPTIONS = [
  { value: '미등록', label: '미등록' },
  { value: '', label: '전체' },
  { value: '등록', label: '등록' },
];

const PENALTY_OPTIONS = [
  { value: '', label: '전체' },
  { value: 'Y', label: 'Y' },
  { value: 'N', label: 'N' },
];

/* ── 그리드 컬럼 (백엔드 응답 필드 기준) ── */
const columns = [
  { key: 'baseMonth', label: '기준년월', width: 80 },
  { key: 'progressStatus', label: '진행상태', width: 80 },
  { key: 'rmsgrade', label: 'RMS등급', width: 80 },
  { key: 'previousMonthMaintenanceYn', label: '전월유지여부', width: 100 },
  { key: 'previousMonthMaintenanceYnAlt', label: '전전월유지여부', width: 100 },
  { key: 'relatedEmployeeCode', label: '관련사원코드', width: 100 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 130 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'colUnnamed', label: '구분1', width: 80 },
  { key: 'colUnnamed2', label: '구분2', width: 80 },
  { key: 'colUnnamed3', label: '구분3', width: 80 },
  { key: 'yn', label: '등록여부', width: 60 },
  { key: 'contractYn', label: '관심계약', width: 80 },
  { key: 'contractYn2', label: '인사유의자', width: 80 },
  { key: 'extractionResult', label: '추출결과', width: 100 },
  { key: 'fileName', label: '사유서파일', width: 120 },
];

export default function HighAmountLapse() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [baseMonth, setBaseMonth] = useState('2026-03');
  const [expirationStartMonth, setExpirationStartMonth] = useState('2022-01');
  const [expirationEndMonth, setExpirationEndMonth] = useState('2022-06');
  const [progressStatus, setProgressStatus] = useState('');
  const [relatedEmployee, setRelatedEmployee] = useState('');
  const [interestContractYn, setInterestContractYn] = useState('');
  const [hrCautionYn, setHrCautionYn] = useState('미등록');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [reasonDocYn, setReasonDocYn] = useState('');
  const [selfContractYn, setSelfContractYn] = useState('');
  const [penalty, setPenalty] = useState('');
  const [activeTab, setActiveTab] = useState<'고액계약' | '사유서 일괄 다운로드'>('고액계약');

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getHighAmountLapse({
          storeCode: getStoreCode(orgValues),
          baseMonth: baseMonth ? baseMonth.replace('-', '') : undefined,
          progressStatus: progressStatus || undefined,
          employeeCode: relatedEmployee || undefined,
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
    },
    [orgValues, baseMonth, progressStatus, relatedEmployee, page],
  );

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} />
          <button type="button" className="btn btn-sm btn-outline-danger" style={{ marginLeft: 8 }}>
            고액미유지건 추출
          </button>
          <DateRangeFilter
            label="소멸월조회"
            startDate={expirationStartMonth}
            endDate={expirationEndMonth}
            onStartDateChange={setExpirationStartMonth}
            onEndDateChange={setExpirationEndMonth}
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="진행상태" options={PROGRESS_STATUS_OPTIONS} value={progressStatus} onChange={setProgressStatus} />
          <SearchInput value={relatedEmployee} onChange={setRelatedEmployee} placeholder="관련임직원" />
          <SelectFilter label="관심계약 등록여부" options={YES_NO_OPTIONS} value={interestContractYn} onChange={setInterestContractYn} />
          <SelectFilter label="인사유의자 등록여부" options={REGISTRATION_OPTIONS} value={hrCautionYn} onChange={setHrCautionYn} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} value={insuranceCompany} onChange={setInsuranceCompany} />
          <TextFilter label="증권번호" value={policyNumber} onChange={setPolicyNumber} placeholder="" />
          <SelectFilter label="사유서" options={YES_NO_OPTIONS} value={reasonDocYn} onChange={setReasonDocYn} />
          <SelectFilter label="사업단 자기계약" options={YES_NO_OPTIONS} value={selfContractYn} onChange={setSelfContractYn} />
          <SelectFilter label="패널티" options={PENALTY_OPTIONS} value={penalty} onChange={setPenalty} />
        </FilterRow>
      </FilterArea>

      <div className="toggle-tabs">
        <button className={`btn btn-sm ${activeTab === '고액계약' ? 'btn-primary' : 'btn-outline-secondary'}`} onClick={() => setActiveTab('고액계약')}>
          고액계약
        </button>
        <button className={`btn btn-sm ${activeTab === '사유서 일괄 다운로드' ? 'btn-primary' : 'btn-outline-secondary'}`} onClick={() => setActiveTab('사유서 일괄 다운로드')}>
          사유서 일괄 다운로드
        </button>
      </div>

      {activeTab === '고액계약' && (
        <DataTable
          columns={columns}
          data={data}
          title="고액계약미유지"
          totalCount={totalCount}
          currentPage={page}
          totalPages={totalPages}
          onPageChange={(p: number) => {
            setPage(p);
            fetchData(p);
          }}
        />
      )}
      {activeTab === '사유서 일괄 다운로드' && (
        <div className="card mt-2">
          <div className="card-body">
            <h6>사유서 일괄 다운로드</h6>
            <div className="page-actions" style={{ justifyContent: 'flex-start', marginTop: 12 }}>
              <button type="button" className="btn btn-sm btn-outline-primary">사유서 업로드</button>
              <button type="button" className="btn btn-sm btn-outline-primary">사유서 다운로드</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
