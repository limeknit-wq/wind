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
  { key: 'recruitEmployeeCode', label: '모집사원코드' },
  { key: 'directStore', label: '점포코드' },
  { key: 'registrationYn', label: '등록여부' },
  { key: 'reasonYn', label: '사유여부' },
  { key: 'currentMonthContractCount', label: '당월계약건수' },
  { key: 'currentMonthContractPremium', label: '당월계약보험료' },
  { key: 'lifeInsuranceCount', label: '생보건수' },
  { key: 'lifeInsurancePremium', label: '생보보험료' },
  { key: 'nonLifeInsuranceCount', label: '손보건수' },
  { key: 'nonLifeInsurancePremium', label: '손보보험료' },
  { key: 'totalCount', label: '총건수' },
  { key: 'totalPremium', label: '총보험료' },
  { key: 'currentMonthRateCount', label: '당월비율건수' },
  { key: 'currentMonthRatePremium', label: '당월비율보험료' },
  { key: 'previousMonthRateCount', label: '전월비율건수' },
  { key: 'previousMonthRatePremium', label: '전월비율보험료' },
  { key: 'twoMonthsAgoRateCount', label: '전전월비율건수' },
  { key: 'twoMonthsAgoRatePremium', label: '전전월비율보험료' },
  { key: 'yn3', label: '비고' },
];

export default function SelfContract() {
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
      const res = await complianceApi.getSelfContracts({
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
          <MonthFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="자기계약" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); fetchData(p); }} />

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
