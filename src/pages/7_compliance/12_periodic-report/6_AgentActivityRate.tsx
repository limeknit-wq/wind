
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'enrolledCount', label: '재적인원' },
  { key: 'activeCount', label: '가동인원' },
  { key: 'activityRate', label: '가동률' },
];

export default function AgentActivityRate() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="조회기간" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="설계사 가동률" totalCount={0} />
    </div>
  );
}
