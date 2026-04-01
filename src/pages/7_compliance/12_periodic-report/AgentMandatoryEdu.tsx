
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { EDUCATION_TYPE_OPTIONS, COMPLETION_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'empCode', label: '사원코드' },
  { key: 'empName', label: '사원명' },
  { key: 'buName', label: '사업단' },
  { key: 'eduType', label: '교육종류' },
  { key: 'isCompleted', label: '이수여부' },
  { key: 'completionDate', label: '이수일' },
];

export default function AgentMandatoryEdu() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="교육종류" options={EDUCATION_TYPE_OPTIONS} />
          <SelectFilter label="이수여부" options={COMPLETION_STATUS_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="설계사대상의무교육 추가교육" totalCount={0} />
    </div>
  );
}
