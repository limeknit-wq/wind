import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, MonthFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'baseMonth', label: '기준년월' },
  { key: 'relatedEmployeeCode', label: '관련사원코드' },
  { key: 'yn', label: '등록여부' },
  { key: 'currentMonth_Count', label: '당월건수' },
  { key: 'currentMonth_Premium', label: '당월보험료' },
  { key: 'previousMonth_Count', label: '전월건수' },
  { key: 'previousMonth_Premium', label: '전월보험료' },
  { key: 'previousMonth_Count2', label: '전전월건수' },
  { key: 'previousMonth_Premium2', label: '전전월보험료' },
  { key: 'count', label: '종신건수' },
  { key: 'premium', label: '종신보험료' },
  { key: 'countRate', label: '건수비율' },
  { key: 'premiumRate', label: '보험료비율' },
  { key: 'guaranteeInsurance', label: '보증보험' },
  { key: 'rmsgrade', label: 'RMS등급' },
];

export default function MultiContractAgent() {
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
      const res = await complianceApi.getContractMulti({
        storeCode: getStoreCode(orgValues),
        baseMonth: baseMonth ? baseMonth.replace('-', '') : undefined,
        employeeCode: employeeCode || undefined,
        page: fetchPage ?? page,
        size: 20,
      });
      const result = res.data as any;
      const content = result?.content ?? result ?? [];
      setData(Array.isArray(content) ? content : []);
      setTotalCount(result?.totalElements ?? (Array.isArray(content) ? content.length : 0));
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
          <MonthFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="계약다건설계사" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); fetchData(p); }} />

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
