
import { useState } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';

const ORG_LEVEL_OPTIONS = [
  { label: '본부', value: '' },
  { label: '지점', value: '지점' },
  { label: '센터', value: '센터' },
];

const columns = [
  { key: 'rank', label: '순위', width: 50, align: 'center' as const },
  { key: 'businessUnit', label: '사업단', width: 80 },
  { key: 'headquarters', label: '본부', width: 80 },
  { key: 'branch', label: '지점', width: 80 },
  { key: 'center', label: '센터(팀)', width: 80 },
  { key: 'employeeName', label: '사원명', width: 80 },
  {
    key: 'totalGroup', label: '합계',
    children: [
      { key: 'totalPremium', label: '보험료', width: 100, align: 'right' as const },
      { key: 'totalConverted', label: '환산보험료', width: 100, align: 'right' as const },
    ],
  },
  {
    key: 'life', label: '생보',
    children: [
      { key: 'lifeCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'lifeMonthlyPremium', label: '월납보험료', width: 90, align: 'right' as const },
      { key: 'lifeFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'lifeMonthlyInsurance', label: '월순보험료', width: 90, align: 'right' as const },
      { key: 'lifeConverted', label: '환산보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'nonLife', label: '손보(장기)',
    children: [
      { key: 'nonLifeCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'nonLifeMonthlyPremium', label: '월납보험료', width: 90, align: 'right' as const },
      { key: 'nonLifeFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'nonLifeMonthlyInsurance', label: '월순보험료', width: 90, align: 'right' as const },
      { key: 'nonLifeConverted', label: '환산보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'auto', label: '자동차',
    children: [
      { key: 'autoCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'autoMonthlyPremium', label: '월납보험료', width: 90, align: 'right' as const },
      { key: 'autoFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'general', label: '일반',
    children: [
      { key: 'generalCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'generalMonthlyPremium', label: '월납보험료', width: 90, align: 'right' as const },
      { key: 'generalFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
    ],
  },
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
