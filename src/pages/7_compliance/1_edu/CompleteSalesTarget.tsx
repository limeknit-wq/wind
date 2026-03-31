
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'empCode', label: '사원코드' },
  { key: 'empName', label: '사원명' },
  { key: 'buName', label: '사업단' },
  { key: 'branchName', label: '지점' },
  { key: 'eduType', label: '교육종류' },
  { key: 'isTarget', label: '대상여부' },
  { key: 'isCompleted', label: '이수여부' },
  { key: 'completionDate', label: '이수일' },
];

export default function CompleteSalesTarget() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="교육종류" options={[]} />
          <SelectFilter label="이수여부" options={[]} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="완전판매교육대상자" totalCount={0} />
    </div>
  );
}
