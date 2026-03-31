
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'branchName', label: '지점' },
  { key: 'empCode', label: '사원코드' },
  { key: 'empName', label: '사원명' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'policyNo', label: '증권번호' },
  { key: 'contractor', label: '계약자' },
  { key: 'premium', label: '보험료' },
];

export default function DuplicateContract() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="보험사" options={[]} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
          <SearchInput placeholder="계약자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="동일계약분산계약" totalCount={0} />
    </div>
  );
}
