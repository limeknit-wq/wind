
import { useState, useEffect} from 'react';
import { statsApi } from '../../../api/4_stats';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter , getStoreCode } from '../../../components/shared/FilterField';

const columns = [
  { key: 'insurerName', label: '보험사' },
  { key: 'count', label: '건수' },
  { key: 'monthlyPremium', label: '월납화보험료' },
  { key: 'premium', label: '보험료' },
  { key: 'convertedPremium', label: '환산보험료' },
  { key: 'adjustedConverted', label: '조정환산액' },
];

export default function InsuranceStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');

  const fetchData = async () => {
    try {
      const res = await statsApi.getInsuranceStatus({
      storeCode: getStoreCode(orgValues),
        org: orgValues.filter(Boolean).join(',') || undefined,
        contractDateFrom: startDate || undefined,
        contractDateTo: endDate || undefined,
      });
      const list = res.data || [];
      setData(list);
      setTotalCount(list.length);
    } catch (error) {
      console.error('Failed to fetch insurance status:', error);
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
          <DateRangeFilter
            label="계약일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="보험사별현황" totalCount={totalCount} />
    </div>
  );
}
