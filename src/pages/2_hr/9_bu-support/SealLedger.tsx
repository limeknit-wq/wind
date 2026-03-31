
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'sealType', label: '인감종류', width: 100 },
  { key: 'registrationDate', label: '등록일', width: 100 },
  { key: 'usage', label: '사용처', width: 120 },
  { key: 'user', label: '사용자', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function SealLedger() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="사용인감대장" totalCount={0} />
    </div>
  );
}
