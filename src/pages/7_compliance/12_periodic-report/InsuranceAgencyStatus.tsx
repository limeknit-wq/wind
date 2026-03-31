
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { DateRangeFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'item', label: '항목' },
  { key: 'value', label: '값' },
];

export default function InsuranceAgencyStatus() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <DateRangeFilter label="기준기간" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="법인보험대리점 현황" totalCount={0} />
    </div>
  );
}
