
import { useState, useEffect} from 'react';
import { statsApi } from '../../../api/4_stats';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, MonthFilter , getStoreCode } from '../../../components/shared/FilterField';

const columns = [
  { key: 'month', label: '월' },
  { key: 'count', label: '건수' },
  { key: 'monthlyPremium', label: '월납화보험료' },
  { key: 'premium', label: '보험료' },
  { key: 'convertedPremium', label: '환산보험료' },
  { key: 'adjustedConverted', label: '조정환산액' },
];

export default function MonthlyPerformance() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [monthFrom, setMonthFrom] = useState('');
  const [monthTo, setMonthTo] = useState('');

  const fetchData = async () => {
    try {
      const res = await statsApi.getMonthlyPerformance({
      storeCode: getStoreCode(orgValues),
        org: orgValues.filter(Boolean).join(',') || undefined,
        performanceMonthFrom: monthFrom || undefined,
        performanceMonthTo: monthTo || undefined,
      });
      const list = res.data || [];
      setData(list);
      setTotalCount(list.length);
    } catch (error) {
      console.error('Failed to fetch monthly performance:', error);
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
          <MonthFilter label="시작월" value={monthFrom} onChange={setMonthFrom} />
          <MonthFilter label="종료월" value={monthTo} onChange={setMonthTo} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="월별업적현황" totalCount={totalCount} />
    </div>
  );
}
