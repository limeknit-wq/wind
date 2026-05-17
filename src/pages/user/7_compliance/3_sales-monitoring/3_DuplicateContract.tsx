
import { useState, useEffect, useCallback} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput , getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'baseMonth', label: '기준년월' },
  { key: 'progressStatus', label: '진행상태' },
  { key: 'category', label: '구분' },
  { key: 'collectionEmployeeCode', label: '수금사원코드' },
  { key: 'collectionSubBranchCode', label: '지점코드' },
  { key: 'directStoreCode', label: '점포코드' },
  { key: 'contractorName', label: '계약자명' },
  { key: 'contractor', label: '계약자코드' },
  { key: 'contractCount', label: '계약건수' },
  { key: 'normal', label: '정상' },
  { key: 'lapsed', label: '실효' },
  { key: 'cancelled', label: '해지' },
  { key: 'withdrawn', label: '철회' },
  { key: 'returned', label: '반송' },
  { key: 'terminated', label: '소멸' },
  { key: 'previousMonth', label: '전월' },
  { key: 'previousMonth2', label: '전전월' },
  { key: 'hrCautionYn', label: '인사유의여부' },
  { key: 'reasonRegistration', label: '사유등록' },
];

export default function DuplicateContract() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');

  const fetchData = useCallback(async (fetchPage?: number) => {
    try {
      const res = await complianceApi.getDuplicateContracts({
      storeCode: getStoreCode(orgValues),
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
  }, [page]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} value={insuranceCompany} onChange={setInsuranceCompany} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
          <SearchInput placeholder="계약자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="동일계약분산계약" totalCount={totalCount} currentPage={page} totalPages={totalPages} onPageChange={(p: number) => { setPage(p); }} />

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
