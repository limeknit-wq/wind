import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, MonthFilter, SelectFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const PROGRESS_STATUS_OPTIONS = [
  { value: '', label: '전체' },
  { value: '본사승인제외', label: '본사승인제외' },
];

const REASON_DOC_OPTIONS = [
  { value: '', label: '전체' },
  { value: 'Y', label: 'Y' },
  { value: 'N', label: 'N' },
];

const REGISTRATION_OPTIONS = [
  { value: '미등록', label: '미등록' },
  { value: '', label: '전체' },
  { value: '등록', label: '등록' },
];

/* ── 그리드 컬럼 (백엔드 응답 필드 기준) ── */
const columns = [
  { key: 'baseMonth', label: '기준년월', width: 80 },
  { key: 'progressStatus', label: '진행상태', width: 80 },
  { key: 'relatedEmployeeCode', label: '관련사원코드', width: 100 },
  { key: 'yn', label: '인사유의자선정', width: 100 },
  { key: 'registration', label: '등록', width: 80 },
  {
    key: 'prevPrevMonthWholeLife',
    label: '전전월종신',
    children: [
      { key: 'twoMonthsAgoPreviousMonthCount', label: '건수', width: 60 },
      { key: 'twoMonthsAgoPreviousMonthPremium', label: '보험료', width: 100 },
    ],
  },
  {
    key: 'prevMonthWholeLife',
    label: '직전월종신',
    children: [
      { key: 'previousMonthCount', label: '건수', width: 60 },
      { key: 'previousMonthPremium', label: '보험료', width: 100 },
    ],
  },
  {
    key: 'wholeLife',
    label: '종신',
    children: [
      { key: 'count', label: '건수', width: 60 },
      { key: 'premium', label: '보험료', width: 100 },
    ],
  },
  {
    key: 'newContract',
    label: '신계약',
    children: [
      { key: 'newContractCount', label: '건수', width: 60 },
      { key: 'newContractPremium', label: '보험료', width: 100 },
    ],
  },
  {
    key: 'wholeLifeRatio',
    label: '종신비율',
    children: [
      { key: 'countRate', label: '건수비율', width: 80 },
      { key: 'premiumRate', label: '보험료비율', width: 90 },
    ],
  },
  { key: 'maintenanceRate_13Installment', label: '13회유지율', width: 100 },
  { key: 'maintenanceRate_18Installment', label: '18회유지율', width: 100 },
  { key: 'maintenanceRate_25Installment', label: '25회유지율', width: 100 },
  { key: 'guaranteeInsuranceTotal', label: '보증보험합계', width: 100 },
  { key: 'rmsgrade', label: 'RMS등급', width: 80 },
];

export default function WholeLifeMulti() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [baseMonth, setBaseMonth] = useState('2022-01');
  const [progressStatus, setProgressStatus] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [reasonDocYn, setReasonDocYn] = useState('');
  const [hrCautionYn, setHrCautionYn] = useState('미등록');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getWholeLifeMulti({
          storeCode: getStoreCode(orgValues),
          baseMonth: baseMonth ? baseMonth.replace('-', '') : undefined,
          employeeCode: employeeCode || undefined,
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
    [orgValues, baseMonth, employeeCode, page],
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
            종신다건 추출
          </button>
          <SelectFilter label="진행상태" options={PROGRESS_STATUS_OPTIONS} value={progressStatus} onChange={setProgressStatus} />
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="관련임직원" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="사유서" options={REASON_DOC_OPTIONS} value={reasonDocYn} onChange={setReasonDocYn} />
          <SelectFilter label="인사유의자 등록여부" options={REGISTRATION_OPTIONS} value={hrCautionYn} onChange={setHrCautionYn} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={data}
        title="종신 계약"
        totalCount={totalCount}
        currentPage={page}
        totalPages={totalPages}
        onPageChange={(p: number) => {
          setPage(p);
          fetchData(p);
        }}
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
          setEmployeeName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
