
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { SelectFilter, SearchInput } from '../../../components/shared/FilterField';

const columns = [
  { key: 'dataType', label: '자료종류' },
  { key: 'dataName', label: '자료명' },
  { key: 'registerDate', label: '등록일' },
  { key: 'remark', label: '비고' },
];

export default function BasicDataList() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <SelectFilter label="자료종류" options={[]} />
          <SearchInput placeholder="자료명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={[]} title="기초자료" totalCount={0} />
    </div>
  );
}
