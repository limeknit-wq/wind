
import { useState, useMemo, useCallback } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import {
  OrgFilter, DateRangeFilter, SelectFilter,
  CheckboxFilter, RadioFilter, SearchInput, getStoreCode,
} from '../../../../components/shared/FilterField';
import { ALL_INSURANCE_OPTIONS, LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS, CONTRACT_STATUS_OPTIONS, INSURANCE_NAME_MAP } from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';
import { naturalCompare } from '../../../../utils/naturalCompare';
import type { ContractMaster } from '../../../../types';

const DATA_SOURCE = 'saeobdan';

const ORG_LEVEL_OPTIONS = [
  { label: '사업단', value: '사업단' },
  { label: '본부', value: '본부' },
  { label: '지점', value: '지점' },
  { label: '센터(팀)', value: '센터' },
  { label: '팀', value: '팀' },
  { label: 'FC', value: 'FC' },
];

const CONTRACT_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '장기', value: '장기' },
  { label: '일반', value: '일반' },
];

const INSURER_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '생보', value: '생보' },
  { label: '손보', value: '손보' },
];

// ── 월납화보험료 계산 ──
const PAYMENT_CYCLE_DIVISOR: Record<string, number> = {
  '월납': 1, '2월납': 2, '3월납': 3, '6월납': 6,
  '연납': 12, '년납': 12, '일시납': 0,
};

function calcMonthlyPremium(c: ContractMaster): number {
  const premium = c.originalPremium ?? 0;
  const cycle = c.paymentCycle ?? '';
  const divisor = PAYMENT_CYCLE_DIVISOR[cycle];
  if (divisor === 0 || divisor === undefined) return 0; // 일시납/알수없음 → 0
  return Math.round(premium / divisor);
}

// ── 상품분류 (SP P_통계_영업일보_총괄 기준) ──
// SP: 계약구분 기준으로 자동차/일반 분리, 나머지는 장기
// SP: 보종상세(=상품종류) 기준으로 보장/저축/연금/종신/변액/기타 세분화
type ProductCategory = 'protection' | 'savings' | 'longTerm' | 'general' | 'etc';
function classifyProduct(c: ContractMaster): ProductCategory {
  const ct = c.contractType ?? '';
  const pg = c.productGroup ?? '';
  // 계약구분 우선 (SP: DELETE WHERE 계약구분 IN ('자동차','일반'))
  if (ct === '일반' || ct === '자동차') return 'general';
  // 상품종류(보종상세) 기준 분류
  if (pg.includes('보장') || pg === 'CI' || pg === '정기') return 'protection';
  if (pg.includes('저축') || pg.includes('변액') || pg === 'VUL' || pg === 'VA') return 'savings';
  // 빈값이거나 분류 안 되는 것 → 기타
  if (!pg || pg === '일반' || pg === '기타') return 'etc';
  return 'longTerm'; // 장기 (연금, 종신 등 나머지)
}

// ── 집계 행 타입 ──
interface AggRow {
  buName: string;
  hqName: string;
  storeName: string;
  storeLevel?: number;
  employeeCode?: string;
  employeeName?: string;
  headCount: number;
  totalCount: number; totalMonthlyPremium: number; totalPremium: number; totalConverted: number; totalAdjusted: number;
  protectionCount: number; protectionMonthlyPremium: number; protectionPremium: number;
  savingsCount: number; savingsMonthlyPremium: number; savingsPremium: number;
  longTermCount: number; longTermMonthlyPremium: number; longTermPremium: number;
  generalCount: number; generalMonthlyPremium: number; generalPremium: number;
  etcCount: number; etcMonthlyPremium: number; etcPremium: number;
  _contracts?: ContractMaster[];
}

function emptyAgg(): Omit<AggRow, 'storeName' | 'buName' | 'hqName'> {
  return {
    headCount: 0,
    totalCount: 0, totalMonthlyPremium: 0, totalPremium: 0, totalConverted: 0, totalAdjusted: 0,
    protectionCount: 0, protectionMonthlyPremium: 0, protectionPremium: 0,
    savingsCount: 0, savingsMonthlyPremium: 0, savingsPremium: 0,
    longTermCount: 0, longTermMonthlyPremium: 0, longTermPremium: 0,
    generalCount: 0, generalMonthlyPremium: 0, generalPremium: 0,
    etcCount: 0, etcMonthlyPremium: 0, etcPremium: 0,
  };
}

function addContract(agg: Omit<AggRow, 'storeName' | 'buName' | 'hqName'>, c: ContractMaster, isBonsa: boolean) {
  const premium = c.originalPremium ?? 0;
  const monthlyP = calcMonthlyPremium(c);
  const converted = isBonsa ? 0 : (c.totalConvertedPremium ?? 0);

  agg.totalCount++;
  agg.totalPremium += premium;
  agg.totalMonthlyPremium += monthlyP;
  agg.totalConverted += converted;

  const cat = classifyProduct(c);
  if (cat === 'protection') { agg.protectionCount++; agg.protectionMonthlyPremium += monthlyP; agg.protectionPremium += premium; }
  if (cat === 'savings') { agg.savingsCount++; agg.savingsMonthlyPremium += monthlyP; agg.savingsPremium += premium; }
  if (cat === 'longTerm') { agg.longTermCount++; agg.longTermMonthlyPremium += monthlyP; agg.longTermPremium += premium; }
  if (cat === 'general') { agg.generalCount++; agg.generalMonthlyPremium += monthlyP; agg.generalPremium += premium; }
  if (cat === 'etc') { agg.etcCount++; agg.etcMonthlyPremium += monthlyP; agg.etcPremium += premium; }
}

function mergeAgg(target: Omit<AggRow, 'storeName' | 'buName' | 'hqName'>, source: Omit<AggRow, 'storeName' | 'buName' | 'hqName'>) {
  target.totalCount += source.totalCount; target.totalMonthlyPremium += source.totalMonthlyPremium; target.totalPremium += source.totalPremium;
  target.totalConverted += source.totalConverted; target.totalAdjusted += source.totalAdjusted;
  target.protectionCount += source.protectionCount; target.protectionMonthlyPremium += source.protectionMonthlyPremium; target.protectionPremium += source.protectionPremium;
  target.savingsCount += source.savingsCount; target.savingsMonthlyPremium += source.savingsMonthlyPremium; target.savingsPremium += source.savingsPremium;
  target.longTermCount += source.longTermCount; target.longTermMonthlyPremium += source.longTermMonthlyPremium; target.longTermPremium += source.longTermPremium;
  target.generalCount += source.generalCount; target.generalMonthlyPremium += source.generalMonthlyPremium; target.generalPremium += source.generalPremium;
  target.etcCount += source.etcCount; target.etcMonthlyPremium += source.etcMonthlyPremium; target.etcPremium += source.etcPremium;
}

// ── 사원별 그룹핑 ──
function groupByEmployee(contracts: ContractMaster[], isBonsa: boolean): Map<string, { agg: ReturnType<typeof emptyAgg>; name: string; bu: string; hq: string; br: string; ct: string; tm: string; contracts: ContractMaster[] }> {
  const map = new Map<string, { agg: ReturnType<typeof emptyAgg>; name: string; bu: string; hq: string; br: string; ct: string; tm: string; contracts: ContractMaster[] }>();
  for (const c of contracts) {
    const empCode = isBonsa ? (c.collectionEmployeeCode ?? '') : (c.recruitEmployeeCode ?? '');
    if (!empCode) continue;
    let entry = map.get(empCode);
    if (!entry) {
      const empName = isBonsa ? (c.collectionEmployeeName ?? '') : (c.recruitEmployeeName ?? '');
      entry = {
        agg: emptyAgg(),
        name: empName,
        bu: c.businessUnitName ?? '',
        hq: c.headquartersName ?? '',
        br: c.subBranchName ?? '',
        ct: c.centerName ?? '',
        tm: c.teamName ?? '',
        contracts: [],
      };
      map.set(empCode, entry);
    }
    addContract(entry.agg, c, isBonsa);
    entry.contracts.push(c);
  }
  return map;
}

// ── 조직 롤업 ──
function buildOrgRows(empMap: Map<string, { agg: ReturnType<typeof emptyAgg>; name: string; bu: string; hq: string; br: string; ct: string; tm: string; contracts: ContractMaster[] }>, orgLevel: string): AggRow[] {
  // FC 레벨 → 사원별
  if (orgLevel === 'FC') {
    const rows: AggRow[] = [];
    for (const [code, e] of empMap) {
      rows.push({ buName: e.bu, hqName: e.hq, storeName: e.br, ctName: e.ct, tmName: e.tm, storeLevel: 10, employeeCode: code, employeeName: e.name, ...e.agg, headCount: 1, _contracts: e.contracts });
    }
    rows.sort((a, b) => naturalCompare(a.buName ?? '', b.buName ?? '') || naturalCompare(a.hqName ?? '', b.hqName ?? '') || naturalCompare(a.employeeName ?? '', b.employeeName ?? ''));
    return rows;
  }

  // 조직별 그룹핑 키 결정
  const keyFn = (e: { bu: string; hq: string; br: string; ct: string; tm: string }): string => {
    if (orgLevel === '사업단') return e.bu || '(미분류)';
    if (orgLevel === '본부') return `${e.bu}|${e.hq || '(미분류)'}`;
    if (orgLevel === '지점') return `${e.bu}|${e.hq}|${e.br || '(미분류)'}`;
    if (orgLevel === '센터') return `${e.bu}|${e.hq}|${e.br}|${e.ct || '(미분류)'}`;
    if (orgLevel === '팀') return `${e.bu}|${e.hq}|${e.br}|${e.ct}|${e.tm || '(미분류)'}`;
    return e.bu || '(미분류)';
  };

  const parseKey = (key: string): { buName: string; hqName: string; storeName: string; ctName: string; tmName: string } => {
    const parts = key.split('|');
    return {
      buName: parts[0] || '',
      hqName: parts[1] || '',
      storeName: parts.length > 2 ? (parts[2] || '') : (parts[parts.length - 1] || '(미분류)'),
      ctName: parts[3] || '',
      tmName: parts[4] || '',
    };
  };

  const grouped = new Map<string, { agg: ReturnType<typeof emptyAgg>; headCount: number; contracts: ContractMaster[] }>();
  for (const [, e] of empMap) {
    const key = keyFn(e);
    let g = grouped.get(key);
    if (!g) {
      g = { agg: emptyAgg(), headCount: 0, contracts: [] };
      grouped.set(key, g);
    }
    mergeAgg(g.agg, e.agg);
    g.headCount++;
    g.contracts.push(...e.contracts);
  }

  const rows: AggRow[] = [];
  for (const [key, g] of grouped) {
    const { buName, hqName, storeName, ctName, tmName } = parseKey(key);
    rows.push({ buName, hqName, storeName, ctName, tmName, ...g.agg, headCount: g.headCount, _contracts: g.contracts } as any);
  }

  // 사업단 레벨에서 미분류/타사업단 병합
  if (orgLevel === '사업단' && rows.length > 1) {
    const maxRow = rows.reduce((a, b) => a.totalCount > b.totalCount ? a : b);
    for (const row of rows) {
      if (row === maxRow) continue;
      mergeAgg(maxRow, row);
      maxRow.headCount += row.headCount;
      maxRow._contracts = [...(maxRow._contracts ?? []), ...(row._contracts ?? [])];
    }
    return [maxRow];
  }

  rows.sort((a, b) => naturalCompare(a.buName, b.buName) || naturalCompare(a.hqName, b.hqName) || naturalCompare(a.storeName, b.storeName));
  return rows;
}

// ── 계약상태 코드→한글 매핑 ──
const STATUS_MAP: Record<string, string> = Object.fromEntries(
  CONTRACT_STATUS_OPTIONS.filter((o) => o.value).map((o) => [o.value, o.label])
);

// ── 컬럼 정의 ──
const dataGroups = [
  {
    key: 'total', label: '전체',
    children: [
      { key: 'totalCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'totalMonthlyPremium', label: '월납화보험료', width: 100, align: 'right' as const },
      { key: 'totalPremium', label: '보험료', width: 100, align: 'right' as const },
      { key: 'totalConverted', label: '환산', width: 90, align: 'right' as const },
      { key: 'totalAdjusted', label: '조정환산', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'protection', label: '보장',
    children: [
      { key: 'protectionCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'protectionMonthlyPremium', label: '월납화보험료', width: 100, align: 'right' as const },
      { key: 'protectionPremium', label: '보험료', width: 100, align: 'right' as const },
    ],
  },
  {
    key: 'savings', label: '저축',
    children: [
      { key: 'savingsCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'savingsMonthlyPremium', label: '월납화보험료', width: 100, align: 'right' as const },
      { key: 'savingsPremium', label: '보험료', width: 100, align: 'right' as const },
    ],
  },
  {
    key: 'longTerm', label: '장기',
    children: [
      { key: 'longTermCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'longTermMonthlyPremium', label: '월납화보험료', width: 100, align: 'right' as const },
      { key: 'longTermPremium', label: '보험료', width: 100, align: 'right' as const },
    ],
  },
  {
    key: 'general', label: '일반',
    children: [
      { key: 'generalCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'generalMonthlyPremium', label: '월납화보험료', width: 100, align: 'right' as const },
      { key: 'generalPremium', label: '보험료', width: 100, align: 'right' as const },
    ],
  },
  {
    key: 'etc', label: '기타',
    children: [
      { key: 'etcCount', label: '건수', width: 60, align: 'right' as const },
      { key: 'etcMonthlyPremium', label: '월납화보험료', width: 100, align: 'right' as const },
      { key: 'etcPremium', label: '보험료', width: 100, align: 'right' as const },
    ],
  },
];

// orgLevel에 따라 조직 컬럼 동적 생성 (txt 기준)
const ORG_COL_MAP: Record<string, { key: string; label: string; width: number }[]> = {
  '사업단': [{ key: 'buName', label: '사업단', width: 120 }],
  '본부': [{ key: 'buName', label: '사업단', width: 120 }, { key: 'hqName', label: '본부', width: 120 }],
  '지점': [{ key: 'buName', label: '사업단', width: 120 }, { key: 'hqName', label: '본부', width: 120 }, { key: 'storeName', label: '지점', width: 120 }],
  '센터': [{ key: 'buName', label: '사업단', width: 120 }, { key: 'hqName', label: '본부', width: 120 }, { key: 'storeName', label: '지점', width: 120 }, { key: 'ctName', label: '센터(팀)', width: 120 }],
  '팀': [{ key: 'buName', label: '사업단', width: 120 }, { key: 'hqName', label: '본부', width: 120 }, { key: 'storeName', label: '지점', width: 120 }, { key: 'ctName', label: '센터(팀)', width: 120 }, { key: 'tmName', label: '팀', width: 100 }],
  'FC': [{ key: 'buName', label: '사업단', width: 120 }, { key: 'hqName', label: '본부', width: 120 }, { key: 'storeName', label: '지점', width: 100 }, { key: 'ctName', label: '센터(팀)', width: 100 }, { key: 'tmName', label: '팀', width: 100 }, { key: 'employeeName', label: '사원명', width: 90 }],
};

function buildOrgColumns(level: string) {
  return [...(ORG_COL_MAP[level] ?? ORG_COL_MAP['사업단']), ...dataGroups];
}

const detailColumns = [
  { key: 'policyNumber', label: '증권번호', width: 110 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 90 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 90 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'productGroup', label: '상품종류', width: 80 },
  { key: '_monthlyPremium', label: '월납화보험료', width: 100, align: 'right' as const },
  { key: 'originalPremium', label: '납입보험료', width: 100, align: 'right' as const },
  { key: 'totalConvertedPremium', label: '환산보험료', width: 100, align: 'right' as const },
  { key: '_adjustedConverted', label: '조정환산액', width: 90, align: 'right' as const },
  { key: 'paymentCycle', label: '납입방법', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'maturityDate', label: '만기일자', width: 90 },
  { key: '_contractStatusName', label: '계약상태', width: 80 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'subBranchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
];

const detailSumFields = ['_monthlyPremium', 'originalPremium', 'totalConvertedPremium', '_adjustedConverted'];

export default function DailyReport() {
  const [rawContracts, setRawContracts] = useState<ContractMaster[]>([]);
  const [detailContracts, setDetailContracts] = useState<(ContractMaster & { _monthlyPremium: number; _adjustedConverted: number })[]>([]);

  // Filter states
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const now = new Date();
  const defaultStart = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-01`;
  const defaultEnd = (() => { const d = new Date(now.getFullYear(), now.getMonth() + 1, 0); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; })();
  const [startDate, setStartDate] = useState(defaultStart);
  const [endDate, setEndDate] = useState(defaultEnd);
  const [paymentMonthly, setPaymentMonthly] = useState(false);
  const [orgLevel, setOrgLevel] = useState('본부');
  const [contractType, setContractType] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const insurerCompanyOptions = useMemo(() => {
    if (insurerType === '생보') return [{ label: '-전체-', value: '' }, ...LIFE_INSURANCE_OPTIONS];
    if (insurerType === '손보') return [{ label: '-전체-', value: '' }, ...NON_LIFE_INSURANCE_OPTIONS];
    return ALL_INSURANCE_OPTIONS;
  }, [insurerType]);
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [includeSubOrg, setIncludeSubOrg] = useState(false);

  const isBonsa = DATA_SOURCE === 'bonsa';

  // ── orgLevel별 동적 컬럼 ──
  const orgColumns = useMemo(() => buildOrgColumns(orgLevel), [orgLevel]);

  // ── 상단 집계 데이터 (프론트 계산) ──
  const upperData = useMemo(() => {
    if (rawContracts.length === 0) return [];
    let filtered = rawContracts;
    // 보험사 필터 (클라이언트)
    if (insurerCode) {
      filtered = filtered.filter((c) => c.insuranceCompanyCode === insurerCode);
    } else if (insurerType === '생보') {
      filtered = filtered.filter((c) => (c.insuranceCompanyCode ?? '').startsWith('ISR1'));
    } else if (insurerType === '손보') {
      filtered = filtered.filter((c) => (c.insuranceCompanyCode ?? '').startsWith('ISR2'));
    }
    // 계약구분 필터 (클라이언트)
    if (contractType) {
      filtered = filtered.filter((c) => c.contractType === contractType || (!c.contractType && contractType === '장기'));
    }
    // 사원명 필터 (클라이언트)
    if (employeeName) {
      filtered = filtered.filter((c) => {
        const name = isBonsa ? c.collectionEmployeeName : c.recruitEmployeeName;
        return name?.includes(employeeName);
      });
    }
    const empMap = groupByEmployee(filtered, isBonsa);
    return buildOrgRows(empMap, orgLevel);
  }, [rawContracts, orgLevel, insurerType, insurerCode, contractType, employeeName, isBonsa]);

  // ── 상단 합계 행 (footer) ──
  const upperFooter = useMemo(() => {
    if (upperData.length === 0) return undefined;
    const sums: Record<string, number> = {};
    const sumFields = ['totalCount', 'totalMonthlyPremium', 'totalPremium', 'totalConverted', 'totalAdjusted',
      'protectionCount', 'protectionMonthlyPremium', 'protectionPremium',
      'savingsCount', 'savingsMonthlyPremium', 'savingsPremium',
      'longTermCount', 'longTermMonthlyPremium', 'longTermPremium',
      'generalCount', 'generalMonthlyPremium', 'generalPremium',
      'etcCount', 'etcMonthlyPremium', 'etcPremium'];
    sumFields.forEach((f) => { sums[f] = 0; });
    upperData.forEach((row: any) => { sumFields.forEach((f) => { sums[f] += (row[f] || 0); }); });
    return sums;
  }, [upperData]);

  // ── 하단 상세 데이터의 합계 ──
  const detailFooter = useMemo(() => {
    if (detailContracts.length === 0) return undefined;
    const sums: Record<string, number> = {};
    detailSumFields.forEach((f) => { sums[f] = 0; });
    detailContracts.forEach((row: any) => {
      detailSumFields.forEach((f) => { sums[f] += (row[f] || 0); });
    });
    return sums;
  }, [detailContracts]);

  const fetchData = async () => {
    const params = {
      storeCode: getStoreCode(orgValues),
      contractDateFrom: startDate || undefined,
      contractDateTo: endDate || undefined,
      paymentMethod: paymentMonthly ? '월납' : undefined,
      contractType: contractType || undefined,
      insurerType: insurerType || undefined,
      insurerCode: insurerCode || undefined,
      employeeCode: employeeCode || undefined,
      dataSource: DATA_SOURCE,
    };
    if (!params.contractDateFrom) return;

    try {
      const res = await statsApi.getDailyReportContracts(params);
      const data = res.data;
      const list: ContractMaster[] = Array.isArray(data) ? data : (data as any)?.content ?? [];
      setRawContracts(list);
    } catch (error) {
      console.error('Failed to fetch daily report contracts:', error);
    }
  };

  const handleRowClick = useCallback((row: AggRow) => {
    const contracts = row._contracts ?? [];
    const enriched = contracts.map((c) => ({
      ...c,
      insuranceCompanyName: INSURANCE_NAME_MAP[c.insuranceCompanyCode ?? ''] ?? c.insuranceCompanyName ?? '',
      _monthlyPremium: calcMonthlyPremium(c),
      _adjustedConverted: Math.round((c.totalConvertedPremium ?? 0) * (c.adjustmentRate ?? 1)),
      _contractStatusName: STATUS_MAP[c.contractStatus ?? ''] ?? c.contractStatus ?? '',
    }));
    setDetailContracts(enriched);
  }, []);

  const handleSearch = () => {
    setDetailContracts([]);
    fetchData();
  };

  const handleCsvDownload = () => {
    const flatCols = flattenColumns(orgColumns);
    exportToCsv(upperData, flatCols, '영업일보');
  };
  const handleExcelDownload = () => {
    const flatCols = flattenColumns(orgColumns);
    exportToExcel(upperData, flatCols, '영업일보');
  };
  const handleDetailCsvDownload = () => {
    const flatCols = flattenColumns(detailColumns);
    exportToCsv(detailContracts, flatCols, '영업일보_상세');
  };
  const handleDetailExcelDownload = () => {
    const flatCols = flattenColumns(detailColumns);
    exportToExcel(detailContracts, flatCols, '영업일보_상세');
  };

  const handleOrgLevelChange = (v: string) => {
    setOrgLevel(v);
    setDetailContracts([]); // 조직레벨 변경 시 상세 초기화
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv onCsvDownload={handleCsvDownload} onExcelDownload={handleExcelDownload}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="계약일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
          <CheckboxFilter label="납입방법" checked={paymentMonthly} onChange={setPaymentMonthly} text="월납" />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="조직레벨" name="orgLevel" value={orgLevel} onChange={handleOrgLevelChange} options={ORG_LEVEL_OPTIONS} />
          <RadioFilter label="계약구분" name="contractType" value={contractType} onChange={setContractType} options={CONTRACT_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="보험사" name="insurerType" value={insurerType} onChange={(v) => { setInsurerType(v); setInsurerCode(''); }} options={INSURER_TYPE_OPTIONS} />
          <SelectFilter label="" value={insurerCode} onChange={setInsurerCode} options={insurerCompanyOptions} width={140} disabled={insurerType === ''} />
          <span className="filter-label">사원</span>
          <SearchInput
            value={employeeCode ? `${employeeCode} ${employeeName}` : ''}
            onChange={(v) => { setEmployeeCode(v); setEmployeeName(''); }}
            onSearch={() => setEmployeeDialogOpen(true)}
            placeholder="사원"
          />
          <CheckboxFilter label="" checked={includeSubOrg} onChange={setIncludeSubOrg} text="조직포함(엑셀다운)" />
        </FilterRow>
      </FilterArea>

      <p className="warning-text">※ 통계관리 메뉴 '월납화보험료' 일시납 합산체외 적용</p>

      <DataTable
        columns={orgColumns}
        data={upperData}
        footerData={upperFooter}
        title="영업일보(인별,조직)"
        totalCount={upperData.length}
        onRowClick={(row) => handleRowClick(row as AggRow)}
        sortable
      />

      <FilterArea showSearch={false} showExcel showCsv onCsvDownload={handleDetailCsvDownload} onExcelDownload={handleDetailExcelDownload}>
        <span />
      </FilterArea>
      <DataTable
        columns={detailColumns}
        data={detailContracts}
        footerData={detailFooter}
        title="영업일보 상세"
        totalCount={detailContracts.length}
        sortable
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
          setEmployeeName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
