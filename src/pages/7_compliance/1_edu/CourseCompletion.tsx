
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'empCode', label: '사원코드' },
  { key: 'empName', label: '사원명' },
  { key: 'buName', label: '사업단' },
  { key: 'branchName', label: '지점' },
  { key: 'courseName', label: '교육과정' },
  { key: 'completionHours', label: '이수시간' },
  { key: 'completionDate', label: '이수일' },
  { key: 'status', label: '상태' },
];

export default function CourseCompletion() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="교육과정" options={[]} />
          <SelectFilter label="상태" options={[]} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="교육과정이수현황" totalCount={0} />
    </div>
  );
}
