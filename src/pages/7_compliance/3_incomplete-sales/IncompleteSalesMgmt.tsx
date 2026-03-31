
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'receiptNo', label: '접수번호' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'policyNo', label: '증권번호' },
  { key: 'contractor', label: '계약자' },
  { key: 'empName', label: '사원명' },
  { key: 'buName', label: '사업단' },
  { key: 'receiptDate', label: '접수일' },
  { key: 'type', label: '유형' },
  { key: 'status', label: '상태' },
];

export default function IncompleteSalesMgmt() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="접수기간" />
          <SelectFilter label="보험사" options={[]} />
          <SelectFilter label="유형" options={[]} />
          <SelectFilter label="상태" options={[]} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
          <SearchInput placeholder="계약자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="불완전판매관리" totalCount={0} />
    </div>
  );
}
