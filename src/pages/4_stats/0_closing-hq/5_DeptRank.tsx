
import { useState, useEffect} from 'react';
import { statsApi } from '../../../api/4_stats';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, SelectFilter , getStoreCode } from '../../../components/shared/FilterField';

const ORG_LEVEL_OPTIONS = [
  { label: '본부', value: '' },
  { label: '지사', value: 'branch' },
  { label: '지점', value: 'subBranch' },
];

const columns = [
  { key: 'rank', label: '순위' },
  { key: 'department', label: '부문' },
  { key: 'count', label: '건수' },
  { key: 'monthlyPremium', label: '월납화보험료' },
  { key: 'premium', label: '보험료' },
  { key: 'convertedPremium', label: '환산보험료' },
  { key: 'adjustedConverted', label: '조정환산액' },
];

export default function DeptRank() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [orgLevel, setOrgLevel] = useState('');

  const fetchData = async () => {
    try {
      const res = await statsApi.getDeptRanking({
      storeCode: getStoreCode(orgValues),
        performanceMonth: performanceMonth || undefined,
        orgLevel: orgLevel || undefined,
      });
      const list = res.data || [];
      setData(list);
      setTotalCount(list.length);
    } catch (error) {
      console.error('Failed to fetch dept ranking:', error);
    }
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <MonthFilter label="업적월" value={performanceMonth} onChange={setPerformanceMonth} />
          <SelectFilter label="조직구분" value={orgLevel} onChange={setOrgLevel} options={ORG_LEVEL_OPTIONS} width={100} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="부문별업적순위" totalCount={totalCount} />
    </div>
  );
}
