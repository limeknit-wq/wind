import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, MonthFilter, SelectFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const CATEGORY_OPTIONS = [
  { value: '', label: '전체' },
  { value: '신계약', label: '신계약' },
  { value: '부활', label: '부활' },
];

const columns = [
  { key: 'performanceMonth', label: '업적년월' },
  { key: 'category', label: '구분' },
  { key: 'employeeCode', label: '사원코드' },
  { key: 'insuranceCompanyCode', label: '보험사코드' },
  { key: 'insuranceTypeCode', label: '보험종목코드' },
  { key: 'newContractCount', label: '신계약건수' },
  { key: 'newContractPremium', label: '신계약보험료' },
  { key: 'countRate', label: '건수비율' },
  { key: 'premiumRate', label: '보험료비율' },
  { key: 'count', label: '전체건수' },
  { key: 'count2', label: '전체건수2' },
  { key: 'count3', label: '전체건수3' },
  { key: 'premium', label: '전체보험료' },
  { key: 'premium2', label: '전체보험료2' },
  { key: 'premium3', label: '전체보험료3' },
];

export default function MonthEndConcentrated() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('2022-01');
  const [category, setCategory] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getMonthEndConcentrated({
        storeCode: getStoreCode(orgValues),
        performanceMonth: performanceMonth ? performanceMonth.replace('-', '') : undefined,
        category: category || undefined,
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
  }, [orgValues, performanceMonth, category, employeeCode, page]);

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <MonthFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} />
          <SelectFilter label="구분" options={CATEGORY_OPTIONS} value={category} onChange={setCategory} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="월말월초집중계약" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); fetchData(p); }} />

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
