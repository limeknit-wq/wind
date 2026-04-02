
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter } from '../../../components/shared/FilterField';
import { ALL_INSURANCE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'count', label: '건수' },
  { key: 'premium', label: '보험료' },
  { key: 'convertedPremium', label: '환산보험료' },
];

export default function NewContractNonlife() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="보험사" options={ALL_INSURANCE_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="신계약현황(손보)" totalCount={0} />
    </div>
  );
}
