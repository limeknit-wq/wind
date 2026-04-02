
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'buName', label: '사업단' },
  { key: 'inspectionCount', label: '점검횟수' },
  { key: 'findingsCount', label: '지적건수' },
  { key: 'actionCompleted', label: '조치완료' },
  { key: 'noAction', label: '미조치' },
];

export default function FieldInspectionStats() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="점검기간" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="현장점검통계" totalCount={0} />
    </div>
  );
}
