
import { useState, useMemo } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';

const RANKING_CONDITION_OPTIONS = [
  { label: '건수', value: '건수' },
  { label: '월초보험료', value: '월초보험료' },
];

const rankingColumns = [
  { key: 'rank', label: '순위', width: 50, align: 'center' as const },
  { key: 'insuranceCompanyName', label: '보험사명', width: 110 },
  {
    key: 'current', label: '당월',
    children: [
      { key: 'contractCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'monthlyPremium', label: '월납화보험료', width: 110, align: 'right' as const },
      { key: 'firstPremium', label: '월초보험료', width: 110, align: 'right' as const },
      { key: 'shareRate', label: '점유율', width: 70, align: 'right' as const },
    ],
  },
  {
    key: 'prev', label: '전월',
    children: [
      { key: 'prevContractCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'prevMonthlyPremium', label: '월납화보험료', width: 110, align: 'right' as const },
      { key: 'prevFirstPremium', label: '월초보험료', width: 110, align: 'right' as const },
    ],
  },
  {
    key: 'change', label: '증감',
    children: [
      { key: 'countChange', label: '건수', width: 60, align: 'right' as const },
      { key: 'monthlyPremiumChange', label: '월납화보험료', width: 110, align: 'right' as const },
      { key: 'firstPremiumChange', label: '월초보험료', width: 110, align: 'right' as const },
    ],
  },
];

const orgRankColumns = [
  { key: 'rank', label: '순위', width: 50, align: 'center' as const },
  { key: 'orgName', label: '조직명', width: 120 },
  { key: 'contractCount', label: '건수', width: 60, align: 'right' as const },
  { key: 'monthlyPremium', label: '월납화보험료', width: 110, align: 'right' as const },
  { key: 'firstPremium', label: '월초보험료', width: 110, align: 'right' as const },
  { key: 'shareRate', label: '점유율', width: 70, align: 'right' as const },
];

const personRankColumns = [
  { key: 'rank', label: '순위', width: 50, align: 'center' as const },
  { key: 'employeeName', label: '사원명', width: 120 },
  { key: 'contractCount', label: '건수', width: 60, align: 'right' as const },
  { key: 'monthlyPremium', label: '월납화보험료', width: 110, align: 'right' as const },
  { key: 'firstPremium', label: '월초보험료', width: 110, align: 'right' as const },
  { key: 'shareRate', label: '점유율', width: 70, align: 'right' as const },
];

function buildSummaryRow(label: string, rows: any[]) {
  return {
    rank: 0,
    insuranceCompanyName: label,
    contractCount: rows.reduce((s, r) => s + (r.contractCount || 0), 0),
    monthlyPremium: rows.reduce((s, r) => s + (r.monthlyPremium || 0), 0),
    firstPremium: rows.reduce((s, r) => s + (r.firstPremium || 0), 0),
    shareRate: '',
    prevContractCount: rows.reduce((s, r) => s + (r.prevContractCount || 0), 0),
    prevMonthlyPremium: rows.reduce((s, r) => s + (r.prevMonthlyPremium || 0), 0),
    prevFirstPremium: rows.reduce((s, r) => s + (r.prevFirstPremium || 0), 0),
    countChange: rows.reduce((s, r) => s + (r.countChange || 0), 0),
    monthlyPremiumChange: rows.reduce((s, r) => s + (r.monthlyPremiumChange || 0), 0),
    firstPremiumChange: rows.reduce((s, r) => s + (r.firstPremiumChange || 0), 0),
  };
}

export default function InsuranceRank() {
  const [data, setData] = useState<any[]>([]);
  const [lifeOrgRanking, setLifeOrgRanking] = useState<any[]>([]);
  const [lifePersonRanking, setLifePersonRanking] = useState<any[]>([]);
  const [nonLifeOrgRanking, setNonLifeOrgRanking] = useState<any[]>([]);
  const [nonLifePersonRanking, setNonLifePersonRanking] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const now = new Date();
  const [performanceMonth, setPerformanceMonth] = useState(`${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`);
  const [rankingCondition, setRankingCondition] = useState('건수');

  const fetchData = async () => {
    try {
      const res = await statsApi.getInsuranceRanking({
        storeCode: getStoreCode(orgValues),
        performanceMonth: performanceMonth?.replace('-', '') || undefined,
        rankingType: rankingCondition || undefined,
        dataSource: 'bonsa',
      });
      const d = res.data as any;
      const list = Array.isArray(d) ? d : Array.isArray(d?.content) ? d.content : [];
      setData(list);
      setLifeOrgRanking(Array.isArray(d?.lifeOrgRanking) ? d.lifeOrgRanking : []);
      setLifePersonRanking(Array.isArray(d?.lifePersonRanking) ? d.lifePersonRanking : []);
      setNonLifeOrgRanking(Array.isArray(d?.nonLifeOrgRanking) ? d.nonLifeOrgRanking : []);
      setNonLifePersonRanking(Array.isArray(d?.nonLifePersonRanking) ? d.nonLifePersonRanking : []);
    } catch (error) {
      console.error('Failed to fetch insurance ranking:', error);
    }
  };

  const { lifeData, nonLifeData } = useMemo(() => {
    const life = data.filter((r) => (r.insuranceCompanyCode || '').startsWith('ISR1'));
    const nonLife = data.filter((r) => (r.insuranceCompanyCode || '').startsWith('ISR2'));

    const lifeSummary = buildSummaryRow('생보합계', life);
    const nonLifeSummary = buildSummaryRow('손보합계', nonLife);

    return {
      lifeData: [lifeSummary, ...life],
      nonLifeData: [nonLifeSummary, ...nonLife],
    };
  }, [data]);

  const handleCsvDownload = () => {
    const flatCols = flattenColumns(rankingColumns);
    exportToCsv([...lifeData, ...nonLifeData], flatCols, '보험사별_실적순위');
  };
  const handleExcelDownload = () => {
    const flatCols = flattenColumns(rankingColumns);
    exportToExcel([...lifeData, ...nonLifeData], flatCols, '보험사별_실적순위');
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel showCsv onCsvDownload={handleCsvDownload} onExcelDownload={handleExcelDownload}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <MonthFilter label="조회년월" value={performanceMonth} onChange={setPerformanceMonth} showQuickButtons />
          <RadioFilter label="순위조건" name="rankingCondition" value={rankingCondition} onChange={setRankingCondition} options={RANKING_CONDITION_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <p className="warning-text">※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용</p>

      <div style={{ display: 'flex', gap: 12 }}>
        <div style={{ flex: 1, minWidth: 0 }}>
          <DataTable
            columns={rankingColumns}
            data={lifeData}
            title="생보순위"
            totalCount={lifeData.length > 1 ? lifeData.length - 1 : 0}
          />
          <div style={{ display: 'flex', gap: 12, marginTop: 12 }}>
            <div style={{ flex: 1, minWidth: 0 }}>
              <DataTable columns={orgRankColumns} data={lifeOrgRanking} title="조직별순위" totalCount={lifeOrgRanking.length} />
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <DataTable columns={personRankColumns} data={lifePersonRanking} title="인별순위" totalCount={lifePersonRanking.length} />
            </div>
          </div>
        </div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <DataTable
            columns={rankingColumns}
            data={nonLifeData}
            title="손보순위"
            totalCount={nonLifeData.length > 1 ? nonLifeData.length - 1 : 0}
          />
          <div style={{ display: 'flex', gap: 12, marginTop: 12 }}>
            <div style={{ flex: 1, minWidth: 0 }}>
              <DataTable columns={orgRankColumns} data={nonLifeOrgRanking} title="조직별순위" totalCount={nonLifeOrgRanking.length} />
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <DataTable columns={personRankColumns} data={nonLifePersonRanking} title="인별순위" totalCount={nonLifePersonRanking.length} />
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
