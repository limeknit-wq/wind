
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { ALL_INSURANCE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'branchName', label: '지점' },
  { key: 'recruiterName', label: '모집사원' },
  { key: 'collectorName', label: '수금사원' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'policyNo', label: '증권번호' },
  { key: 'premium', label: '보험료' },
];

export default function RecruiterCollectorDiff() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="모집사원" />
          <SearchInput placeholder="수금사원" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="모집자수금자상이" totalCount={0} />
    </div>
  );
}
