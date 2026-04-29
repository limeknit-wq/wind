import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateFilter, SelectFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: '사업단명', label: '사업단', width: 100 },
  { key: '본부명', label: '본부', width: 100 },
  { key: '지점명', label: '지점', width: 100 },
  { key: '센터명', label: '센터', width: 100 },
  { key: '당월', label: '당월', width: 60 },
  { key: '전월', label: '전월', width: 60 },
  { key: '전전월', label: '전전월', width: 60 },
  { key: '사업단장', label: '사업단장', width: 70 },
  { key: '본부장', label: '본부장', width: 60 },
  { key: '지점장', label: '지점장', width: 60 },
  { key: 'FC', label: 'FC', width: 60 },
  { key: '내근', label: '내근', width: 60 },
];

export default function BranchHeadcount() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [closedIncluded, setClosedIncluded] = useState(false);
  const [baseDate, setBaseDate] = useState('2022-01');
  const [channel, setChannel] = useState('');

  const fetchData = () => {
    const storeCode = getStoreCode(orgValues);
    if (!storeCode || !baseDate) return;

    // Convert YYYY-MM-DD to YYYYMM
    const baseMonth = baseDate.replace(/-/g, '').substring(0, 6);

    hrApi.getBranchEnrollment({
      baseMonth,
      storeCode,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <CheckboxFilter label="폐쇄조직포함" checked={closedIncluded} onChange={setClosedIncluded} />
        </FilterRow>
        <FilterRow>
          <DateFilter label="기준일자" value={baseDate} onChange={setBaseDate} />
          <SelectFilter label="채널" value={channel} onChange={setChannel} options={['- 전체 -']} width={80} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="지점별 재적" totalCount={totalCount} />
    </div>
  );
}
