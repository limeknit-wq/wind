
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'rank', label: '순위' },
  { key: 'department', label: '부문' },
  { key: 'count', label: '건수' },
  { key: 'monthlyPremium', label: '월납화보험료' },
  { key: 'premium', label: '보험료' },
  { key: 'convertedPremium', label: '환산보험료' },
  { key: 'adjustedConverted', label: '조정환산액' },
];

export default function DeptRank() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="계약일자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="부문별업적순위" totalCount={0} />
    </div>
  );
}
