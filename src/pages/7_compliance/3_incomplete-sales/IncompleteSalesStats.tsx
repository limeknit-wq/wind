
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'lifeCount', label: '생보건수' },
  { key: 'nonLifeCount', label: '손보건수' },
  { key: 'totalCount', label: '합계건수' },
  { key: 'ratio', label: '비율' },
];

export default function IncompleteSalesStats() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="조회기간" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="불완전판매통계" totalCount={0} />
    </div>
  );
}
