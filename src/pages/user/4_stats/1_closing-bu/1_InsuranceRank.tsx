
import { useState, useMemo } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';
import type { ContractMaster } from '../../../../types';

const DATA_SOURCE = 'saeobdan';

const RANKING_CONDITION_OPTIONS = [
  { label: '건수', value: '건수' },
  { label: '월초보험료', value: '월초보험료' },
];

/* ── 납입주기 필터 (월납,6월납,연납,년납만 포함 — MegaNet 동일) ── */
const VALID_PAYMENT_CYCLES = ['월납', '6월납', '연납', '년납'];

/* ── 전월 제외 계약상태 ── */
const EXCLUDED_PREV_STATUSES = ['C02', 'C04', 'C09', 'C11'];

/* ── 월납화보험료 계산 ── */
const PAYMENT_CYCLE_DIVISOR: Record<string, number> = {
  '월납': 1, '2월납': 2, '3월납': 3, '6월납': 6,
  '연납': 12, '년납': 12, '일시납': 0,
};
function calcMonthlyPremium(c: ContractMaster): number {
  const premium = c.originalPremium ?? 0;
  const divisor = PAYMENT_CYCLE_DIVISOR[c.paymentCycle ?? ''];
  if (divisor === 0 || divisor === undefined) return 0;
  return Math.round(premium / divisor);
}

/* ── ISR 분류 ── */
function isLife(code: string) { return code.startsWith('ISR1'); }
function isNonLife(code: string) { return code.startsWith('ISR2'); }

/* ── 집계 타입 ── */
interface IsrAgg {
  insuranceCompanyCode: string;
  insuranceCompanyName: string;
  count: number;
  monthlyPremium: number;
  firstPremium: number;
  prevCount: number;
  prevMonthlyPremium: number;
  prevFirstPremium: number;
}

interface OrgAgg {
  orgName: string;
  count: number;
  monthlyPremium: number;
  firstPremium: number;
}

interface PersonAgg {
  employeeCode: string;
  employeeName: string;
  count: number;
  monthlyPremium: number;
  firstPremium: number;
}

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

/* ── 점유율 (소수 1자리 %) ── */
function shareRate(value: number, total: number): string {
  if (total <= 0) return '0.0';
  return (Math.floor((value / total) * 1000) / 10).toFixed(1);
}

export default function InsuranceRank() {
  const [rawContracts, setRawContracts] = useState<ContractMaster[]>([]);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const now = new Date();
  const [performanceMonth, setPerformanceMonth] = useState(`${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`);
  const [rankingCondition, setRankingCondition] = useState('월초보험료');
  const [selectedLifeIsr, setSelectedLifeIsr] = useState<string | null>(null);
  const [selectedNonLifeIsr, setSelectedNonLifeIsr] = useState<string | null>(null);

  const fetchData = async () => {
    try {
      const res = await statsApi.getInsuranceRankingContracts({
        storeCode: getStoreCode(orgValues),
        performanceMonth: performanceMonth?.replace('-', '') || undefined,
        dataSource: DATA_SOURCE,
      });
      setRawContracts(Array.isArray(res.data) ? res.data : []);
    } catch (error) {
      console.error('Failed to fetch insurance ranking contracts:', error);
    }
  };

  /* ── 당월/전월 분리 + ISR 집계 ── */
  const { lifeData, nonLifeData, lifeOrgRanking, lifePersonRanking, nonLifeOrgRanking, nonLifePersonRanking } = useMemo(() => {
    const monthStr = performanceMonth.replace('-', ''); // YYYYMM
    const currentMonthFrom = monthStr + '01';

    // 납입주기 필터
    const valid = rawContracts.filter(c => VALID_PAYMENT_CYCLES.includes(c.paymentCycle || ''));

    // 당월: contractDate >= currentMonthFrom && contractStatus === 'C01'
    const currentContracts = valid.filter(c =>
      (c.contractDate || '') >= currentMonthFrom && c.contractStatus === 'C01'
    );
    // 전월: contractDate < currentMonthFrom && contractStatus NOT IN excluded
    const prevContracts = valid.filter(c =>
      (c.contractDate || '') < currentMonthFrom && !EXCLUDED_PREV_STATUSES.includes(c.contractStatus || '')
    );

    // ── ISR별 집계 ──
    const isrMap = new Map<string, IsrAgg>();

    for (const c of currentContracts) {
      const isr = c.insuranceCompanyCode || '';
      if (!isr) continue;
      let agg = isrMap.get(isr);
      if (!agg) {
        agg = { insuranceCompanyCode: isr, insuranceCompanyName: c.insuranceCompanyName || isr,
          count: 0, monthlyPremium: 0, firstPremium: 0,
          prevCount: 0, prevMonthlyPremium: 0, prevFirstPremium: 0 };
        isrMap.set(isr, agg);
      }
      agg.count++;
      agg.monthlyPremium += calcMonthlyPremium(c);
      agg.firstPremium += c.originalPremium ?? 0;
    }

    for (const c of prevContracts) {
      const isr = c.insuranceCompanyCode || '';
      if (!isr) continue;
      let agg = isrMap.get(isr);
      if (!agg) {
        agg = { insuranceCompanyCode: isr, insuranceCompanyName: c.insuranceCompanyName || isr,
          count: 0, monthlyPremium: 0, firstPremium: 0,
          prevCount: 0, prevMonthlyPremium: 0, prevFirstPremium: 0 };
        isrMap.set(isr, agg);
      }
      agg.prevCount++;
      agg.prevMonthlyPremium += calcMonthlyPremium(c);
      agg.prevFirstPremium += c.originalPremium ?? 0;
    }

    // ── 생보/손보 분리 ──
    const allIsrs = [...isrMap.values()];
    const lifeIsrs = allIsrs.filter(a => isLife(a.insuranceCompanyCode));
    const nonLifeIsrs = allIsrs.filter(a => isNonLife(a.insuranceCompanyCode));

    // 카테고리별 당월 월초보험료 합계 (점유율 분모)
    const lifeTotal = lifeIsrs.reduce((s, a) => s + a.firstPremium, 0);
    const nonLifeTotal = nonLifeIsrs.reduce((s, a) => s + a.firstPremium, 0);

    // 정렬 기준
    const sortKey = rankingCondition === '건수' ? 'count' : 'firstPremium';

    function toRows(isrs: IsrAgg[], categoryTotal: number) {
      const sorted = [...isrs].sort((a, b) => (b[sortKey] as number) - (a[sortKey] as number));
      const rows = sorted.map((a, i) => ({
        rank: i + 1,
        insuranceCompanyCode: a.insuranceCompanyCode,
        insuranceCompanyName: a.insuranceCompanyName,
        contractCount: a.count,
        monthlyPremium: a.monthlyPremium,
        firstPremium: a.firstPremium,
        shareRate: shareRate(a.firstPremium, categoryTotal),
        prevContractCount: a.prevCount,
        prevMonthlyPremium: a.prevMonthlyPremium,
        prevFirstPremium: a.prevFirstPremium,
        countChange: a.count - a.prevCount,
        monthlyPremiumChange: a.monthlyPremium - a.prevMonthlyPremium,
        firstPremiumChange: a.firstPremium - a.prevFirstPremium,
      }));
      // 합계행
      const summary = {
        rank: 0,
        insuranceCompanyCode: '',
        insuranceCompanyName: categoryTotal === lifeTotal ? '생보합계' : '손보합계',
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

    // ── 조직별/인별 순위 (당월 기준, 생보/손보 분리) ──
    const isBonsa = DATA_SOURCE === 'bonsa';

    function buildOrgRanking(contracts: ContractMaster[]): typeof lifeOrgData {
      const byOrg = new Map<string, OrgAgg>();
      for (const c of contracts) {
        // 본사=수금사원 기준 조직, 사업단=모집사원 기준 조직
        const orgName = c.headquartersName || c.businessUnitName || '미분류';
        let agg = byOrg.get(orgName);
        if (!agg) { agg = { orgName, count: 0, monthlyPremium: 0, firstPremium: 0 }; byOrg.set(orgName, agg); }
        agg.count++;
        agg.monthlyPremium += calcMonthlyPremium(c);
        agg.firstPremium += c.originalPremium ?? 0;
      }
      const totalFP = contracts.reduce((s, c) => s + (c.originalPremium ?? 0), 0);
      return [...byOrg.values()]
        .sort((a, b) => b.firstPremium - a.firstPremium)
        .map((a, i) => ({
          rank: i + 1, orgName: a.orgName,
          contractCount: a.count, monthlyPremium: a.monthlyPremium, firstPremium: a.firstPremium,
          shareRate: shareRate(a.firstPremium, totalFP),
        }));
    }

    function buildPersonRanking(contracts: ContractMaster[]): typeof lifePersonData {
      const byPerson = new Map<string, PersonAgg>();
      for (const c of contracts) {
        const empCode = isBonsa ? (c.collectionEmployeeCode || '') : (c.recruitEmployeeCode || '');
        const empName = isBonsa ? (c.collectionEmployeeName || empCode) : (c.recruitEmployeeName || empCode);
        if (!empCode) continue;
        let agg = byPerson.get(empCode);
        if (!agg) { agg = { employeeCode: empCode, employeeName: empName, count: 0, monthlyPremium: 0, firstPremium: 0 }; byPerson.set(empCode, agg); }
        agg.count++;
        agg.monthlyPremium += calcMonthlyPremium(c);
        agg.firstPremium += c.originalPremium ?? 0;
      }
      const totalFP = contracts.reduce((s, c) => s + (c.originalPremium ?? 0), 0);
      return [...byPerson.values()]
        .sort((a, b) => b.firstPremium - a.firstPremium)
        .map((a, i) => ({
          rank: i + 1, employeeName: a.employeeName,
          contractCount: a.count, monthlyPremium: a.monthlyPremium, firstPremium: a.firstPremium,
          shareRate: shareRate(a.firstPremium, totalFP),
        }));
    }

    // 생보/손보 당월 계약 분리
    const lifeCurrentContracts = currentContracts.filter(c => isLife(c.insuranceCompanyCode || ''));
    const nonLifeCurrentContracts = currentContracts.filter(c => isNonLife(c.insuranceCompanyCode || ''));

    const lifeOrgData = buildOrgRanking(lifeCurrentContracts);
    const lifePersonData = buildPersonRanking(lifeCurrentContracts);
    const nonLifeOrgData = buildOrgRanking(nonLifeCurrentContracts);
    const nonLifePersonData = buildPersonRanking(nonLifeCurrentContracts);

    return {
      lifeData: toRows(lifeIsrs, lifeTotal),
      nonLifeData: toRows(nonLifeIsrs, nonLifeTotal),
      lifeOrgRanking: lifeOrgData,
      lifePersonRanking: lifePersonData,
      nonLifeOrgRanking: nonLifeOrgData,
      nonLifePersonRanking: nonLifePersonData,
    };
  }, [rawContracts, performanceMonth, rankingCondition]);

  const handleCsvDownload = () => {
    const flatCols = flattenColumns(rankingColumns);
    exportToCsv([...lifeData, ...nonLifeData], flatCols, '보험사별_실적순위');
  };
  const handleExcelDownload = () => {
    const flatCols = flattenColumns(rankingColumns);
    exportToExcel([...lifeData, ...nonLifeData], flatCols, '보험사별_실적순위');
  };

  // 행 선택 → 해당 보험사의 조직별/인별 순위 필터링
  const filteredLifeOrgRanking = useMemo(() => {
    if (!selectedLifeIsr) return lifeOrgRanking;
    // 선택된 보험사로 필터링된 데이터 기반 조직순위 재계산 필요 → 현재는 전체 표시
    return lifeOrgRanking;
  }, [lifeOrgRanking, selectedLifeIsr]);

  const filteredNonLifeOrgRanking = useMemo(() => {
    if (!selectedNonLifeIsr) return nonLifeOrgRanking;
    return nonLifeOrgRanking;
  }, [nonLifeOrgRanking, selectedNonLifeIsr]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel showCsv onCsvDownload={handleCsvDownload} onExcelDownload={handleExcelDownload}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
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
            onRowClick={(row) => setSelectedLifeIsr(row.insuranceCompanyCode || null)}
            sortable
          />
          <div style={{ display: 'flex', gap: 12, marginTop: 12 }}>
            <div style={{ flex: 1, minWidth: 0 }}>
              <DataTable columns={orgRankColumns} data={filteredLifeOrgRanking} title="조직별순위" totalCount={filteredLifeOrgRanking.length} sortable />
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <DataTable columns={personRankColumns} data={lifePersonRanking} title="인별순위" totalCount={lifePersonRanking.length} sortable />
            </div>
          </div>
        </div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <DataTable
            columns={rankingColumns}
            data={nonLifeData}
            title="손보순위"
            totalCount={nonLifeData.length > 1 ? nonLifeData.length - 1 : 0}
            onRowClick={(row) => setSelectedNonLifeIsr(row.insuranceCompanyCode || null)}
            sortable
          />
          <div style={{ display: 'flex', gap: 12, marginTop: 12 }}>
            <div style={{ flex: 1, minWidth: 0 }}>
              <DataTable columns={orgRankColumns} data={filteredNonLifeOrgRanking} title="조직별순위" totalCount={filteredNonLifeOrgRanking.length} sortable />
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <DataTable columns={personRankColumns} data={nonLifePersonRanking} title="인별순위" totalCount={nonLifePersonRanking.length} sortable />
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
