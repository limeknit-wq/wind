import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateFilter, SelectFilter, CheckboxFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'businessUnit', label: '사업단', width: 80 },
  { key: 'headquarters', label: '본부', width: 80 },
  { key: 'branch', label: '지점', width: 100 },
  { key: 'headcount', label: '재적인원', width: 70 },
  { key: 'fcCount', label: 'FC', width: 60 },
  { key: 'omCount', label: 'OM', width: 60 },
  { key: 'smCount', label: 'SM', width: 60 },
  { key: 'fmCount', label: 'FM', width: 60 },
  { key: 'tmCount', label: 'TM', width: 60 },
  { key: 'executiveCount', label: '임직원', width: 60 },
  { key: 'othersCount', label: '기타', width: 60 },
];

export default function BranchHeadcount() {
  const [data] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [closedIncluded, setClosedIncluded] = useState(false);
  const [baseDate, setBaseDate] = useState('');
  const [channel, setChannel] = useState('');

  const handleSearch = () => {};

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
      <DataTable columns={columns} data={data} title="지점별 재적" totalCount={0} />
    </div>
  );
}
