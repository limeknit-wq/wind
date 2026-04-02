
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'businessUnit', label: '사업단', width: 100 },
  { key: 'branch', label: '지점', width: 100 },
  { key: 'manager', label: '담당자', width: 80 },
  { key: 'duty', label: '직무', width: 100 },
  { key: 'contact', label: '연락처', width: 120 },
  { key: 'email', label: '이메일', width: 150 },
];

export default function DutyContact() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="직무담당 연락망" totalCount={0} />
    </div>
  );
}
