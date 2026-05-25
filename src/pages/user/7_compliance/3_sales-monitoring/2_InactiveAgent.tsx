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
  { value: '지점처리', label: '지점처리' },
  { value: '사업단처리', label: '사업단처리' },
  { value: '본사검토', label: '본사검토' },
  { value: '본사승인', label: '본사승인' },
  { value: '반려', label: '반려' },
];

const columns = [
  { key: 'baseMonth', label: '기준년월' },
  { key: 'progressStatus', label: '진행상태' },
  { key: 'relatedEmployeeCode', label: '사원코드' },
  { key: 'yn', label: '등록여부' },
  { key: 'col3', label: '사원명' },
  { key: 'col32', label: '입사일' },
  { key: 'col33', label: '직급' },
  { key: 'col6', label: '사업단' },
  { key: 'col62', label: '지점' },
  { key: 'col63', label: '센터' },
  { key: 'count_CurrentMonth', label: '당월건수' },
  { key: 'count_M1', label: '1개월전' },
  { key: 'count_M2', label: '2개월전' },
  { key: 'count_M3', label: '3개월전' },
  { key: 'count_M4', label: '4개월전' },
  { key: 'count_M5', label: '5개월전' },
  { key: 'count_M6', label: '6개월전' },
  { key: 'registration', label: '등록' },
];

export default function InactiveAgent() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [baseMonth, setBaseMonth] = useState('2022-01');
  const [progressStatus, setProgressStatus] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getInactiveAgents({
        storeCode: getStoreCode(orgValues),
        baseMonth: baseMonth ? baseMonth.replace('-', '') : undefined,
        progressStatus: progressStatus || undefined,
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
  }, [orgValues, baseMonth, progressStatus, employeeCode, page]);

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <MonthFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} />
          <SelectFilter label="진행상태" options={PROGRESS_STATUS_OPTIONS} value={progressStatus} onChange={setProgressStatus} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="비가동자" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); fetchData(p); }} />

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
