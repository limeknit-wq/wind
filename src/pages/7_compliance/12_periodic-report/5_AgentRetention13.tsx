
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'targetCount', label: '대상인원' },
  { key: 'settledCount', label: '정착인원' },
  { key: 'settlementRate', label: '정착율' },
];

export default function AgentRetention13() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="조회기간" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="13차월 설계사 정착율" totalCount={0} />
    </div>
  );
}
