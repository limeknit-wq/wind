
import { useState } from 'react';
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
  { key: 'employeeCode', label: '사원코드' },
  { key: 'insuranceCompanyCode', label: '보험사코드' },
  { key: 'policyNumber', label: '증권번호' },
  { key: 'contractStatus', label: '계약상태' },
  { key: 'collectionStatus', label: '수금상태' },
  { key: 'contractDate', label: '계약일' },
  { key: 'lastPaymentMonth', label: '최종납입월도' },
  { key: 'lastPayDate', label: '최종납입일' },
  { key: 'elapsedInstallment', label: '경과회차' },
  { key: 'lastPaymentInstallment', label: '최종납입회차' },
  { key: 'colUnnamed', label: '구분' },
  { key: 'maintenance', label: '유지여부' },
];

export default function RetentionDetail() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = async (page: number) => {
    try {
      const res = await complianceApi.getRetentionDetail({ storeCode: getStoreCode(orgValues), page, size: 20 });
      setData(res.data.content || []);
      setTotalCount(res.data.totalElements || 0);
      setTotalPages(res.data.totalPages || 0);
      setCurrentPage(page);
    } catch (e) {
      console.error(e);
    }
  };

  const handleSearch = () => fetchData(0);
  const handlePageChange = (page: number) => fetchData(page);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="유지율상세"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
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
