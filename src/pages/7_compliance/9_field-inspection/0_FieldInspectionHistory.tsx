
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { INSPECTION_TYPE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'inspectionDate', label: '점검일' },
  { key: 'buName', label: '사업단' },
  { key: 'branchName', label: '지점' },
  { key: 'inspector', label: '점검자' },
  { key: 'inspectionType', label: '점검유형' },
  { key: 'findings', label: '지적사항' },
  { key: 'actionStatus', label: '조치현황' },
];

export default function FieldInspectionHistory() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="점검기간" />
          <SelectFilter label="점검유형" options={INSPECTION_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="점검자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="현장점검이력관리" totalCount={0} />
    </div>
  );
}
