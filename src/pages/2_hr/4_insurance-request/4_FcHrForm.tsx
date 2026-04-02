
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'formName', label: '양식명', width: 200 },
  { key: 'category', label: '구분', width: 100 },
  { key: 'registrationDate', label: '등록일', width: 100 },
  { key: 'download', label: '다운로드', width: 100 },
];

export default function FcHrForm() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="FC인사양식" totalCount={0} />
    </div>
  );
}
