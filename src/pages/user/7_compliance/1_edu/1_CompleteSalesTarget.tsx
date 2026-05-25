import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

/* ── 탭1: 대상사원 조회 컬럼 (txt 기준) ── */
const targetEmployeeColumns = [
  { key: 'checkbox', label: '', width: 40 },
  { key: 'targetYear', label: '대상년도', width: 80 },
  {
    key: 'completeSalesEdu',
    label: '완전판매교육',
    children: [
      { key: 'completionPeriod', label: '이수기간', width: 120 },
      { key: 'completionDate', label: '이수일자', width: 100 },
    ],
  },
  {
    key: 'employeeInfo',
    label: '사원정보',
    children: [
      { key: 'buName', label: '사업단명', width: 100 },
      { key: 'hqName', label: '본부명', width: 100 },
      { key: 'branchName', label: '지점명', width: 100 },
      { key: 'centerName', label: '센터명', width: 100 },
      { key: 'teamName', label: '팀명', width: 80 },
      { key: 'employeeCode', label: '사원코드', width: 90 },
      { key: 'employeeName', label: '사원명', width: 80 },
      { key: 'employmentStatus', label: '재직구분', width: 80 },
      { key: 'associationNumber', label: '협회고유번호', width: 120 },
    ],
  },
  {
    key: 'targetCount',
    label: '대상건수',
    children: [
      { key: 'targetLifeCount', label: '생보', width: 60 },
      { key: 'targetNonlifeCount', label: '손보', width: 60 },
      { key: 'targetTotalCount', label: '합계', width: 60 },
    ],
  },
  {
    key: 'incompleteSalesCount',
    label: '불판건수',
    children: [
      { key: 'incompleteLifeCount', label: '생보', width: 60 },
      { key: 'incompleteNonlifeCount', label: '손보', width: 60 },
      { key: 'incompleteTotalCount', label: '합계', width: 60 },
    ],
  },
  {
    key: 'incompleteSalesRate',
    label: '불판율',
    children: [
      { key: 'incompleteLifeRate', label: '생보', width: 60 },
      { key: 'incompleteNonlifeRate', label: '손보', width: 60 },
      { key: 'incompleteTotalRate', label: '합계', width: 60 },
    ],
  },
];

/* ── 탭2: 비매칭 조회 컬럼 (txt 기준) ── */
const unmatchedColumns = [
  { key: 'checkbox', label: '', width: 40 },
  { key: 'targetYear', label: '대상년도', width: 80 },
  {
    key: 'employeeInfo2',
    label: '사원정보',
    children: [
      { key: 'employeeCode', label: '사원코드', width: 90 },
      { key: 'employeeName', label: '사원명', width: 80 },
      { key: 'employmentStatus', label: '재직구분', width: 80 },
      { key: 'associationNumber', label: '협회고유번호', width: 120 },
    ],
  },
  { key: 'matchingStatus', label: '매칭', width: 60 },
  {
    key: 'targetCount2',
    label: '대상건수',
    children: [
      { key: 'targetLifeCount', label: '생보', width: 60 },
      { key: 'targetNonlifeCount', label: '손보', width: 60 },
      { key: 'targetTotalCount', label: '합계', width: 60 },
    ],
  },
  {
    key: 'incompleteSalesCount2',
    label: '불판건수',
    children: [
      { key: 'incompleteLifeCount', label: '생보', width: 60 },
      { key: 'incompleteNonlifeCount', label: '손보', width: 60 },
      { key: 'incompleteTotalCount', label: '합계', width: 60 },
    ],
  },
  {
    key: 'incompleteSalesRate2',
    label: '불판율',
    children: [
      { key: 'incompleteLifeRate', label: '생보', width: 60 },
      { key: 'incompleteNonlifeRate', label: '손보', width: 60 },
      { key: 'incompleteTotalRate', label: '합계', width: 60 },
    ],
  },
  {
    key: 'completeSalesEdu2',
    label: '완전판매교육',
    children: [
      { key: 'completionPeriod', label: '이수기간', width: 120 },
      { key: 'completionDate', label: '이수일자', width: 100 },
    ],
  },
];

/* ── 탭3: 대상자 대비 이수율 컬럼 (txt 기준) ── */
const completionRateColumns = [
  { key: 'checkbox', label: '', width: 40 },
  { key: 'targetYear', label: '대상년도', width: 80 },
  {
    key: 'branchInfo',
    label: '지점정보',
    children: [
      { key: 'buName', label: '사업단명', width: 120 },
      { key: 'hqName', label: '본부명', width: 120 },
      { key: 'branchName', label: '지점명', width: 120 },
    ],
  },
  {
    key: 'completeSalesEdu3',
    label: '완전판매교육',
    children: [
      { key: 'targetCount', label: '대상인원', width: 80 },
      { key: 'completionCount', label: '이수인원', width: 80 },
      { key: 'completionRate', label: '이수율', width: 80 },
    ],
  },
];

type TabType = 'target' | 'unmatched' | 'rate';

export default function CompleteSalesTarget() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [employeeKeyword, setEmployeeKeyword] = useState('');
  const [targetYear, setTargetYear] = useState('2022');
  const [activeTab, setActiveTab] = useState<TabType>('target');

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getCompletionStatus({
          storeCode: getStoreCode(orgValues),
          employeeCode: employeeKeyword || undefined,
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
    [orgValues, employeeKeyword, page],
  );

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  const currentColumns =
    activeTab === 'target' ? targetEmployeeColumns :
    activeTab === 'unmatched' ? unmatchedColumns :
    completionRateColumns;

  const tabTitle =
    activeTab === 'target' ? '대상사원 조회' :
    activeTab === 'unmatched' ? '비매칭 조회' :
    '대상자 대비 이수율';

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <TextFilter label="사원" value={employeeKeyword} onChange={setEmployeeKeyword} placeholder="사원명/사원코드" />
          <div className="filter-field">
            <label className="filter-label">대상년도</label>
            <input
              type="number"
              className="form-control form-control-sm"
              style={{ width: 80 }}
              value={targetYear}
              onChange={(e) => setTargetYear(e.target.value)}
              min={2000}
              max={2099}
            />
          </div>
        </FilterRow>
      </FilterArea>

      <p className="text-muted" style={{ fontSize: 12, margin: '8px 0' }}>
        *직전년도 불판건수 3건 이상 & 불판율 1% 이상인 자는 당해년도에 완전판매교육을 이수하여야 할
      </p>

      <div className="toggle-tabs">
        <button className={`btn btn-sm ${activeTab === 'target' ? 'btn-primary' : 'btn-outline-secondary'}`} onClick={() => setActiveTab('target')}>
          대상사원 조회
        </button>
        <button className={`btn btn-sm ${activeTab === 'unmatched' ? 'btn-primary' : 'btn-outline-secondary'}`} onClick={() => setActiveTab('unmatched')}>
          비매칭 조회
        </button>
        <button className={`btn btn-sm ${activeTab === 'rate' ? 'btn-primary' : 'btn-outline-secondary'}`} onClick={() => setActiveTab('rate')}>
          대상자 대비 이수율
        </button>
      </div>

      <BasicTable
        columns={currentColumns}
        data={data}
        title={tabTitle}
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
