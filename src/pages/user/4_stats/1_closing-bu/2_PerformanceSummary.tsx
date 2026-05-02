
import { useState } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, getStoreCode } from '../../../../components/shared/FilterField';

const columns = [
  { key: 'businessUnit', label: '사업단', width: 90 },
  {
    key: 'headCount', label: '인원',
    children: [
      { key: 'headCountTotal', label: '총인원', width: 60, align: 'right' as const },
      { key: 'headCountActive', label: '활동인원', width: 60, align: 'right' as const },
      { key: 'activeRate', label: '활동율(%)', width: 70, align: 'right' as const },
    ],
  },
  {
    key: 'life', label: '생보',
    children: [
      { key: 'lifeCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'lifeMonthlyPremium', label: '월납보험료', width: 90, align: 'right' as const },
      { key: 'lifeFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'lifeMonthlyInsurance', label: '월순보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'lifeDetail', label: '생보 상세',
    children: [
      { key: 'lifeWholeLife', label: '종신', width: 70, align: 'right' as const },
      { key: 'lifeProtection', label: '보장', width: 70, align: 'right' as const },
      { key: 'lifeCi', label: 'CI', width: 70, align: 'right' as const },
      { key: 'lifeExecutive', label: '임원', width: 70, align: 'right' as const },
      { key: 'lifeTerm', label: '정기', width: 70, align: 'right' as const },
      { key: 'lifeAnnuity', label: '연금', width: 70, align: 'right' as const },
      { key: 'lifeAnnuitySavings', label: '연금저축', width: 80, align: 'right' as const },
      { key: 'lifeVariableWholeLife', label: '변액종신', width: 80, align: 'right' as const },
      { key: 'lifeVul', label: 'VUL', width: 70, align: 'right' as const },
      { key: 'lifeVa', label: 'VA', width: 70, align: 'right' as const },
    ],
  },
  {
    key: 'nonLife', label: '손보',
    children: [
      { key: 'nonLifeCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'nonLifeMonthlyPremium', label: '월납보험료', width: 90, align: 'right' as const },
      { key: 'nonLifeFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'nonLifeMonthlyInsurance', label: '월순보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'nonLifeDetail', label: '손보 상세',
    children: [
      { key: 'nonLifeProtection', label: '보장', width: 70, align: 'right' as const },
      { key: 'nonLifeAnnuity', label: '연금', width: 70, align: 'right' as const },
      { key: 'nonLifeProperty', label: '재산', width: 70, align: 'right' as const },
      { key: 'nonLifeSavings', label: '저축', width: 70, align: 'right' as const },
    ],
  },
  {
    key: 'auto', label: '자동차',
    children: [
      { key: 'autoCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'autoPremium', label: '보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'general', label: '일반',
    children: [
      { key: 'generalCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'generalPremium', label: '보험료', width: 90, align: 'right' as const },
    ],
  },
];

export default function PerformanceSummary() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');

  const fetchData = async () => {
    try {
      const res = await statsApi.getPerformanceSummary({
        storeCode: getStoreCode(orgValues),
        org: orgValues.filter(Boolean).join(',') || undefined,
        performanceMonth: performanceMonth || undefined,
      });
      const list = Array.isArray(res.data) ? res.data : res.data ? [res.data] : [];
      setData(list);
      setTotalCount(list.length);
    } catch (error) {
      console.error('Failed to fetch performance summary:', error);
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
      <DataTable columns={columns} data={data} title="업적총괄" totalCount={totalCount} />
    </div>
  );
}
