
import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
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
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = (page = 0) => {
    complianceApi.getRecruiterCollectorDiff({
      storeCode: getStoreCode(orgValues), page, size: 20 }).then((res) => {
      const result = res.data as any;
      setData(result.content ?? result);
      setTotalCount(result.totalElements ?? (result.content ?? result).length);
      setTotalPages(Math.ceil((result.totalElements ?? (result.content ?? result).length) / 20));
      setCurrentPage(page);
    });
  };

  const handleSearch = () => { fetchData(0); };
  const handlePageChange = (page: number) => { fetchData(page); };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="모집사원" onSearch={() => setEmployeeDialogOpen(true)} />
          <SearchInput placeholder="수금사원" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="모집자수금자상이" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />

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
