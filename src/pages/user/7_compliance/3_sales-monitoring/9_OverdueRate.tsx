import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, MonthFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'baseMonth', label: '기준년월', width: 90 },
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 100 },
  {
    key: 'm0Group', label: 'M0',
    children: [
      { key: 'm0', label: '모집고', width: 80 },
      { key: 'm0_Maintenance', label: '유지고', width: 80 },
      { key: 'm0_OverdueRate', label: '연체율', width: 80 },
    ],
  },
  {
    key: 'm1Group', label: 'M1',
    children: [
      { key: 'm1', label: '모집고', width: 80 },
      { key: 'm1_Maintenance', label: '유지고', width: 80 },
      { key: 'm1_OverdueRate', label: '연체율', width: 80 },
    ],
  },
  {
    key: 'm2Group', label: 'M2',
    children: [
      { key: 'm2', label: '모집고', width: 80 },
      { key: 'm2_Maintenance', label: '유지고', width: 80 },
      { key: 'm2_OverdueRate', label: '연체율', width: 80 },
    ],
  },
  {
    key: 'm3Group', label: 'M3',
    children: [
      { key: 'm3', label: '모집고', width: 80 },
      { key: 'm3_Maintenance', label: '유지고', width: 80 },
      { key: 'm3_OverdueRate', label: '연체율', width: 80 },
    ],
  },
  {
    key: 'm4Group', label: 'M4',
    children: [
      { key: 'm4', label: '모집고', width: 80 },
      { key: 'm4_Maintenance', label: '유지고', width: 80 },
      { key: 'm4_OverdueRate', label: '연체율', width: 80 },
    ],
  },
  {
    key: 'm5Group', label: 'M5',
    children: [
      { key: 'm5', label: '모집고', width: 80 },
      { key: 'm5_Maintenance', label: '유지고', width: 80 },
      { key: 'm5_OverdueRate', label: '연체율', width: 80 },
    ],
  },
  { key: 'registerEmployeeCode', label: '등록사원코드', width: 100 },
  { key: 'registerDate', label: '등록일자', width: 100 },
];

export default function OverdueRate() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [baseMonth, setBaseMonth] = useState('2022-01');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getOverdueRate({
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
  }, [orgValues, baseMonth, employeeCode, page]);

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <MonthFilter label="산출년월" value={baseMonth} onChange={setBaseMonth} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="연체율" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); fetchData(p); }} />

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
