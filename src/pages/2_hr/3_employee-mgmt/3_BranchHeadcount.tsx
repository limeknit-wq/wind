
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'businessUnit', label: '사업단', width: 100 },
  { key: 'headquarters', label: '본부', width: 100 },
  { key: 'branch', label: '지점', width: 100 },
  { key: 'headcount', label: '재적인원', width: 80 },
  { key: 'appointed', label: '위촉직', width: 80 },
  { key: 'executive', label: '임직원', width: 80 },
  { key: 'others', label: '기타', width: 80 },
];

export default function BranchHeadcount() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="지점별 재적" totalCount={0} />
    </div>
  );
}
