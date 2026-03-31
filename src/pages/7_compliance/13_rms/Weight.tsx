
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { SelectFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'indicatorName', label: '지표명' },
  { key: 'currentWeight', label: '현재가중치' },
  { key: 'newWeight', label: '변경가중치' },
];

export default function Weight() {
  const handleSearch = () => {};
  const handleSave = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <SelectFilter label="지표그룹" options={[]} />
        </FilterRow>
      </FilterArea>
      <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: '8px' }}>
        <button type="button" className="btn btn-sm btn-primary" onClick={handleSave}>저장</button>
      </div>
      <DataTable columns={columns} data={[]} title="가중치설정" totalCount={0} />
    </div>
  );
}
