
import { useState, useEffect } from 'react';
import { statsApi } from '../../../api/4_stats';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'division', label: '사업단' },
  { key: 'count', label: '건수' },
  { key: 'monthlyPremium', label: '월납화보험료' },
  { key: 'premium', label: '보험료' },
  { key: 'convertedPremium', label: '환산보험료' },
  { key: 'adjustedConverted', label: '조정환산액' },
];

export default function PerformanceSummary() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = async () => {
    try {
      const res = await statsApi.getPerformanceSummary();
      setData(res.data);
      setTotalCount(res.data.length);
    } catch (error) {
      console.error('Failed to fetch performance summary:', error);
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
          <OrgFilter />
          <DateRangeFilter label="계약일자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="업적총괄" totalCount={totalCount} />
    </div>
  );
}
