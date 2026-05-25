import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, MonthFilter, InsurerFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'baseMonth', label: '기준년월' },
  { key: 'relatedEmployeeCode', label: '관련사원코드' },
  { key: 'insuranceCompanyCode', label: '보험사코드' },
  { key: 'policyNumber', label: '증권번호' },
  { key: 'insuranceType', label: '보험종목' },
  { key: 'premium', label: '보험료' },
  { key: 'installment', label: '회차' },
  { key: 'contractor', label: '계약자' },
  { key: 'recruitEmployeeCode', label: '모집사원코드' },
  { key: 'collectionEmployeeCode', label: '수금사원코드' },
  { key: 'contractDate', label: '계약일' },
  { key: 'contractStatus', label: '계약상태' },
  { key: 'productName', label: '상품명' },
];

export default function RecruiterCollectorDiff() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [baseMonth, setBaseMonth] = useState('2022-01');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getRecruiterCollectorDiff({
        storeCode: getStoreCode(orgValues),
        baseMonth: baseMonth ? baseMonth.replace('-', '') : undefined,
        employeeCode: employeeCode || undefined,
        insurerType: insurerType || undefined,
        insuranceCompanyCode: insurerCode || undefined,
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
  }, [orgValues, baseMonth, insurerType, insurerCode, employeeCode, page]);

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
          <InsurerFilter typeValue={insurerType} companyValue={insurerCode} onTypeChange={setInsurerType} onCompanyChange={setInsurerCode} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="모집자수금자상이" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); fetchData(p); }} />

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
