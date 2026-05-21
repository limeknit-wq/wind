
import { useState, useMemo } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';

const DATA_SOURCE = 'saeobdan';

const RANKING_CONDITION_OPTIONS = [
  { label: '건수', value: '건수' },
  { label: '월초보험료', value: '월초보험료' },
];

/* ── 테이블 컬럼 ── */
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

/* ── 서버 ISR 행 → 프론트 테이블 행 변환 ── */
function toIsrTableRows(isrRows: any[], category: string, rankingCondition: string) {
  const filtered = isrRows.filter((r: any) => r.category === category);
  const sortKey = rankingCondition === '건수' ? 'currentCount' : 'currentFirstPremium';
  const sorted = [...filtered].sort((a, b) => (b[sortKey] || 0) - (a[sortKey] || 0));

  const rows = sorted.map((r: any, i: number) => ({
    rank: i + 1,
    insuranceCompanyName: r.insurerName || r.insurerCode || '',
    contractCount: r.currentCount || 0,
    monthlyPremium: r.currentMonthlyPremium || 0,
    firstPremium: r.currentFirstPremium || 0,
    shareRate: r.shareRate != null ? Number(r.shareRate).toFixed(1) : '0.0',
    prevContractCount: r.prevCount || 0,
    prevMonthlyPremium: r.prevMonthlyPremium || 0,
    prevFirstPremium: r.prevFirstPremium || 0,
    countChange: r.diffCount || 0,
    monthlyPremiumChange: r.diffMonthlyPremium || 0,
    firstPremiumChange: r.diffFirstPremium || 0,
  }));

  const summary = {
    rank: 0,
    insuranceCompanyName: category === '생보' ? '생보합계' : '손보합계',
    contractCount: rows.reduce((s, r) => s + r.contractCount, 0),
    monthlyPremium: rows.reduce((s, r) => s + r.monthlyPremium, 0),
    firstPremium: rows.reduce((s, r) => s + r.firstPremium, 0),
    shareRate: '',
    prevContractCount: rows.reduce((s, r) => s + r.prevContractCount, 0),
    prevMonthlyPremium: rows.reduce((s, r) => s + r.prevMonthlyPremium, 0),
    prevFirstPremium: rows.reduce((s, r) => s + r.prevFirstPremium, 0),
    countChange: rows.reduce((s, r) => s + r.countChange, 0),
    monthlyPremiumChange: rows.reduce((s, r) => s + r.monthlyPremiumChange, 0),
    firstPremiumChange: rows.reduce((s, r) => s + r.firstPremiumChange, 0),
  };
  return [summary, ...rows];
}

/* ── 조직/인별 행에 순위+contractCount 매핑 ── */
function mapRankingRows(rows: any[]) {
  return rows.map((r: any, i: number) => ({
    ...r,
    rank: i + 1,
    contractCount: r.count || 0,
    shareRate: r.shareRate != null ? Number(r.shareRate).toFixed(1) : '0.0',
  }));
}

export default function InsuranceRank() {
  const [serverResult, setServerResult] = useState<any>(null);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const _now = new Date();
  const [performanceMonth, setPerformanceMonth] = useState(`${_now.getFullYear()}-${String(_now.getMonth() + 1).padStart(2, '0')}`);
  const [rankingCondition, setRankingCondition] = useState('건수');

  const fetchData = async () => {
    try {
      const res = await statsApi.getInsuranceRankingAggregated({
        storeCode: getStoreCode(orgValues),
        performanceMonth: performanceMonth?.replace('-', '') || undefined,
        dataSource: DATA_SOURCE,
        rankingType: rankingCondition || undefined,
      });
      const data = Array.isArray(res.data) && res.data.length > 0 ? res.data[0] : null;
      setServerResult(data);
    } catch (error) {
      console.error('Failed to fetch insurance ranking:', error);
    }
  };

  const { lifeData, nonLifeData, lifeOrgRanking, lifePersonRanking, nonLifeOrgRanking, nonLifePersonRanking } = useMemo(() => {
    if (!serverResult) return { lifeData: [], nonLifeData: [], lifeOrgRanking: [], lifePersonRanking: [], nonLifeOrgRanking: [], nonLifePersonRanking: [] };
    const isrRows = serverResult.insuranceRanking || [];
    return {
      lifeData: toIsrTableRows(isrRows, '생보', rankingCondition),
      nonLifeData: toIsrTableRows(isrRows, '손보', rankingCondition),
      lifeOrgRanking: mapRankingRows(serverResult.lifeOrgRanking || []),
      lifePersonRanking: mapRankingRows(serverResult.lifePersonRanking || []),
      nonLifeOrgRanking: mapRankingRows(serverResult.nonLifeOrgRanking || []),
      nonLifePersonRanking: mapRankingRows(serverResult.nonLifePersonRanking || []),
    };
  }, [serverResult, rankingCondition]);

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
