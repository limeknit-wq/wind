
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { SelectFilter } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { INDICATOR_GROUP_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'accyymm', label: '지표명' },
  { key: 'cdBranch', label: '현재가중치' },
  { key: 't01F01', label: '변경가중치' },
];

export default function Weight() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [indicatorGroup, setIndicatorGroup] = useState('');

  const fetchData = () => {
    complianceApi.getRmsWeights().then((res) => {
      setData(res.data);
      setTotalCount(res.data.length);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };
  const handleSave = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <SelectFilter label="지표그룹" options={INDICATOR_GROUP_OPTIONS} value={indicatorGroup} onChange={setIndicatorGroup} />
        </FilterRow>
      </FilterArea>
      <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: '8px' }}>
        <button type="button" className="btn btn-sm btn-primary" onClick={handleSave}>저장</button>
      </div>
      <DataTable columns={columns} data={data} title="가중치설정" totalCount={totalCount} />
    </div>
  );
}
