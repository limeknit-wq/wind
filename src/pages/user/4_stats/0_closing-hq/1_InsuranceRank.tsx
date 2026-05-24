
import { useState, useMemo } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, MonthFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { exportToExcel, flattenColumns } from '../../../../utils/exportUtils';
import type { ContractMaster } from '../../../../types';

const DATA_SOURCE = 'bonsa';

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

/* ── 메인 테이블 고정 높이 (조회 전후 동일 크기) ── */
const MAIN_TABLE_HEIGHT = 500;
const SUB_TABLE_HEIGHT = 320;

/* ── 점유율 (소수 1자리 %) ── */
function shareRate(value: number, total: number): string {
  if (total <= 0) return '0.0';
  return (Math.floor((value / total) * 1000) / 10).toFixed(1);
}

/* ── 조직별 순위 생성 ── */
function buildOrgRanking(
  contracts: ContractMaster[],
  rankingCondition: string,
): { rank: number; orgName: string; contractCount: number; monthlyPremium: number; firstPremium: number; shareRate: string }[] {
  const byOrg = new Map<string, OrgAgg>();
  for (const c of contracts) {
    const orgName = c.headquartersName || c.businessUnitName || '미분류';
    let agg = byOrg.get(orgName);
    if (!agg) { agg = { orgName, count: 0, monthlyPremium: 0, firstPremium: 0 }; byOrg.set(orgName, agg); }
    agg.count++;
    agg.monthlyPremium += calcMonthlyPremium(c);
    agg.firstPremium += c.originalPremium ?? 0;
  }
  const totalFP = contracts.reduce((s, c) => s + (c.originalPremium ?? 0), 0);
  const sortKey = rankingCondition === '건수' ? 'count' : 'firstPremium';
  return [...byOrg.values()]
    .sort((a, b) => (b[sortKey] as number) - (a[sortKey] as number))
    .map((a, i) => ({
      rank: i + 1, orgName: a.orgName,
      contractCount: a.count, monthlyPremium: a.monthlyPremium, firstPremium: a.firstPremium,
      shareRate: shareRate(a.firstPremium, totalFP),
    }));
}

/* ── 인별 순위 생성 ── */
function buildPersonRanking(
  contracts: ContractMaster[],
  rankingCondition: string,
  isBonsa: boolean,
): { rank: number; employeeName: string; contractCount: number; monthlyPremium: number; firstPremium: number; shareRate: string }[] {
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
  const sortKey = rankingCondition === '건수' ? 'count' : 'firstPremium';
  return [...byPerson.values()]
    .sort((a, b) => (b[sortKey] as number) - (a[sortKey] as number))
    .map((a, i) => ({
      rank: i + 1, employeeName: a.employeeName,
      contractCount: a.count, monthlyPremium: a.monthlyPremium, firstPremium: a.firstPremium,
      shareRate: shareRate(a.firstPremium, totalFP),
    }));
}

export default function InsuranceRank() {
  const [rawContracts, setRawContracts] = useState<ContractMaster[]>([]);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const now = new Date();
  const [performanceMonth, setPerformanceMonth] = useState(`${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`);
  const [searchedMonth, setSearchedMonth] = useState(performanceMonth); // 조회 실행된 월 (입력과 분리)
  const [rankingCondition, setRankingCondition] = useState('월초보험료');
  const [selectedLifeIsr, setSelectedLifeIsr] = useState<string | null>(null);
  const [selectedNonLifeIsr, setSelectedNonLifeIsr] = useState<string | null>(null);

  const fetchData = async () => {
    setSelectedLifeIsr(null);
    setSelectedNonLifeIsr(null);
    setSearchedMonth(performanceMonth); // 조회 시점의 월 저장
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

  /* ── Phase 1: 당월/전월 분리 + ISR 집계 + 당월 계약 보존 ── */
  const { lifeData, nonLifeData, lifeCurrentContracts, nonLifeCurrentContracts } = useMemo(() => {
    const monthStr = searchedMonth.replace('-', ''); // 검색된 월 기준 (입력 변경에 반응 안 함)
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

    const lifeTotal = lifeIsrs.reduce((s, a) => s + a.firstPremium, 0);
    const nonLifeTotal = nonLifeIsrs.reduce((s, a) => s + a.firstPremium, 0);

    const sortKey = rankingCondition === '건수' ? 'count' : 'firstPremium';

    function toRows(isrs: IsrAgg[], categoryTotal: number, isLifeCategory: boolean) {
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
      const summary = {
        rank: 0,
        insuranceCompanyCode: '',
        insuranceCompanyName: isLifeCategory ? '생보합계' : '손보합계',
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

    // 생보/손보 당월 계약 분리 (조직별/인별 순위 계산용)
    const _lifeCurrentContracts = currentContracts.filter(c => isLife(c.insuranceCompanyCode || ''));
    const _nonLifeCurrentContracts = currentContracts.filter(c => isNonLife(c.insuranceCompanyCode || ''));

    return {
      lifeData: toRows(lifeIsrs, lifeTotal, true),
      nonLifeData: toRows(nonLifeIsrs, nonLifeTotal, false),
      lifeCurrentContracts: _lifeCurrentContracts,
      nonLifeCurrentContracts: _nonLifeCurrentContracts,
    };
  }, [rawContracts, searchedMonth, rankingCondition]);

  /* ── Phase 2: 생보 조직별/인별 순위 (선택된 보험사 기준, __ALL__=전체) ── */
  const { filteredLifeOrgRanking, filteredLifePersonRanking } = useMemo(() => {
    if (!selectedLifeIsr) return { filteredLifeOrgRanking: [], filteredLifePersonRanking: [] };
    const contracts = selectedLifeIsr === '__ALL__'
      ? lifeCurrentContracts
      : lifeCurrentContracts.filter(c => c.insuranceCompanyCode === selectedLifeIsr);
    return {
      filteredLifeOrgRanking: buildOrgRanking(contracts, rankingCondition),
      filteredLifePersonRanking: buildPersonRanking(contracts, rankingCondition, DATA_SOURCE === 'bonsa'),
    };
  }, [lifeCurrentContracts, selectedLifeIsr, rankingCondition]);

  /* ── Phase 3: 손보 조직별/인별 순위 (선택된 보험사 기준, __ALL__=전체) ── */
  const { filteredNonLifeOrgRanking, filteredNonLifePersonRanking } = useMemo(() => {
    if (!selectedNonLifeIsr) return { filteredNonLifeOrgRanking: [], filteredNonLifePersonRanking: [] };
    const contracts = selectedNonLifeIsr === '__ALL__'
      ? nonLifeCurrentContracts
      : nonLifeCurrentContracts.filter(c => c.insuranceCompanyCode === selectedNonLifeIsr);
    return {
      filteredNonLifeOrgRanking: buildOrgRanking(contracts, rankingCondition),
      filteredNonLifePersonRanking: buildPersonRanking(contracts, rankingCondition, DATA_SOURCE === 'bonsa'),
    };
  }, [nonLifeCurrentContracts, selectedNonLifeIsr, rankingCondition]);

  /* ── 선택 행 인덱스 (하이라이트용, __ALL__=합계행=index 0) ── */
  const selectedLifeIdx = useMemo(() => {
    if (!selectedLifeIsr) return undefined;
    if (selectedLifeIsr === '__ALL__') return 0;
    return lifeData.findIndex(r => r.insuranceCompanyCode === selectedLifeIsr);
  }, [lifeData, selectedLifeIsr]);

  const selectedNonLifeIdx = useMemo(() => {
    if (!selectedNonLifeIsr) return undefined;
    if (selectedNonLifeIsr === '__ALL__') return 0;
    return nonLifeData.findIndex(r => r.insuranceCompanyCode === selectedNonLifeIsr);
  }, [nonLifeData, selectedNonLifeIsr]);

  /* ── 엑셀 다운로드 ── */
  const handleLifeExcelDownload = () => {
    const flatCols = flattenColumns(rankingColumns);
    exportToExcel(lifeData, flatCols, '생보_실적순위');
  };
  const handleNonLifeExcelDownload = () => {
    const flatCols = flattenColumns(rankingColumns);
    exportToExcel(nonLifeData, flatCols, '손보_실적순위');
  };
  const handleAllExcelDownload = () => {
    const flatCols = flattenColumns(rankingColumns);
    exportToExcel([...lifeData, ...nonLifeData], flatCols, '보험사별_실적순위');
  };

  /* ── 행 클릭 핸들러 (합계행 클릭 시 전체 표시, 재클릭 시 해제) ── */
  const handleLifeRowClick = (row: any) => {
    const isr = row.insuranceCompanyCode || '__ALL__';
    setSelectedLifeIsr(prev => prev === isr ? null : isr);
  };
  const handleNonLifeRowClick = (row: any) => {
    const isr = row.insuranceCompanyCode || '__ALL__';
    setSelectedNonLifeIsr(prev => prev === isr ? null : isr);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel onExcelDownload={handleAllExcelDownload}>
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
        {/* ── 생보 영역 ── */}
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ position: 'relative' }}>
            <DataTable
              columns={rankingColumns}
              data={lifeData}
              title="생보순위"
              totalCount={lifeData.length > 1 ? lifeData.length - 1 : 0}
              onRowClick={handleLifeRowClick}
              selectedIndex={selectedLifeIdx}
              pageSize={100}
              sortable
              scrollable
              scrollMaxHeight={MAIN_TABLE_HEIGHT}
              style={{ height: MAIN_TABLE_HEIGHT + 30 }}
            />
            <button
              type="button"
              className="btn btn-sm"
              style={{ position: 'absolute', top: 2, right: 0, fontSize: '11px', padding: '2px 10px', zIndex: 1 }}
              onClick={handleLifeExcelDownload}
            >
              엑셀
            </button>
          </div>
          <div style={{ display: 'flex', gap: 12, marginTop: 12 }}>
            <div style={{ flex: 1, minWidth: 0 }}>
              <BasicTable columns={orgRankColumns} data={filteredLifeOrgRanking} title="조직별순위" height={SUB_TABLE_HEIGHT} />
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <BasicTable columns={personRankColumns} data={filteredLifePersonRanking} title="인별순위" height={SUB_TABLE_HEIGHT} />
            </div>
          </div>
        </div>

        {/* ── 손보 영역 ── */}
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ position: 'relative' }}>
            <DataTable
              columns={rankingColumns}
              data={nonLifeData}
              title="손보순위"
              totalCount={nonLifeData.length > 1 ? nonLifeData.length - 1 : 0}
              onRowClick={handleNonLifeRowClick}
              selectedIndex={selectedNonLifeIdx}
              pageSize={100}
              sortable
              scrollable
              scrollMaxHeight={MAIN_TABLE_HEIGHT}
              style={{ height: MAIN_TABLE_HEIGHT + 30 }}
            />
            <button
              type="button"
              className="btn btn-sm"
              style={{ position: 'absolute', top: 2, right: 0, fontSize: '11px', padding: '2px 10px', zIndex: 1 }}
              onClick={handleNonLifeExcelDownload}
            >
              엑셀
            </button>
          </div>
          <div style={{ display: 'flex', gap: 12, marginTop: 12 }}>
            <div style={{ flex: 1, minWidth: 0 }}>
              <BasicTable columns={orgRankColumns} data={filteredNonLifeOrgRanking} title="조직별순위" height={SUB_TABLE_HEIGHT} />
            </div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <BasicTable columns={personRankColumns} data={filteredNonLifePersonRanking} title="인별순위" height={SUB_TABLE_HEIGHT} />
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
