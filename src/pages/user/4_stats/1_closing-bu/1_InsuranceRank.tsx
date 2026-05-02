
import { useState } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter , getStoreCode } from '../../../../components/shared/FilterField';

const columns = [
  { key: 'rank', label: '순위', width: 50, align: 'center' as const },
  { key: 'insuranceCompanyName', label: '보험사', width: 110 },
  {
    key: 'current', label: '당월',
    children: [
      { key: 'contractCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'monthlyPremium', label: '월납보험료', width: 100, align: 'right' as const },
      { key: 'firstPremium', label: '초회보험료', width: 100, align: 'right' as const },
      { key: 'shareRate', label: '점유율(%)', width: 80, align: 'right' as const },
    ],
  },
  {
    key: 'prev', label: '전월',
    children: [
      { key: 'prevContractCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'prevMonthlyPremium', label: '월납보험료', width: 100, align: 'right' as const },
      { key: 'prevFirstPremium', label: '초회보험료', width: 100, align: 'right' as const },
    ],
  },
  {
    key: 'change', label: '증감',
    children: [
      { key: 'countChange', label: '건수', width: 60, align: 'right' as const },
      { key: 'monthlyPremiumChange', label: '월납보험료', width: 100, align: 'right' as const },
      { key: 'firstPremiumChange', label: '초회보험료', width: 100, align: 'right' as const },
    ],
  },
];

export default function InsuranceRank() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');

  const fetchData = async () => {
    try {
      const res = await statsApi.getInsuranceRanking({
      storeCode: getStoreCode(orgValues),
        performanceMonth: performanceMonth || undefined,
      });
      const list = res.data || [];
      setData(list);
      setTotalCount(list.length);
    } catch (error) {
      console.error('Failed to fetch insurance ranking:', error);
    }
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <MonthFilter label="업적월" value={performanceMonth} onChange={setPerformanceMonth} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="보험사별 실적순위" totalCount={totalCount} />
    </div>
  );
}
