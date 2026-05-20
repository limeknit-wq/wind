
import { useState, useMemo } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter, DateRangeFilter, SelectFilter, TextFilter,
  CheckboxFilter, RadioFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import {
  ALL_INSURANCE_OPTIONS, LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS,
  CONTRACT_STATUS_OPTIONS, EMPLOYEE_STATUS_OPTIONS,
} from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';
import type { ContractMaster } from '../../../../types';

const DATA_SOURCE = 'saeobdan';

type OrgEmployee = {
  employeeCode: string; employeeName: string;
  buName: string; hqName: string; brName: string; ctName: string; tmName: string;
};

const ORG_LEVEL_OPTIONS = [
  { label: '사업단', value: '사업단' },
  { label: '본부', value: '본부' },
  { label: '지점', value: '지점' },
  { label: '센터(팀)', value: '센터' },
  { label: '팀', value: '팀' },
  { label: 'FC', value: 'FC' },
];

const PRODUCT_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '장기', value: '장기' },
  { label: '일반', value: '일반' },
  { label: '자동차', value: '자동차' },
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
  if (divisor === 0 || divisor === undefined) return 0;
  return Math.round(premium / divisor);
}

// ── 집계 행 타입 ──
interface AggRow {
  buName: string;
  hqName: string;
  brName: string;
  ctName: string;
  tmName: string;
  storeName: string;
  employeeCode?: string;
  employeeName?: string;
  headCountTotal: number;
  headCountActive: number;
  activeRate: string;
  // 생보
  lifeCount: number; lifeMonthlyPremium: number; lifeFirstPremium: number; lifeMonthlyInsurance: number;
  // 손보 장기
  nonLifeCount: number; nonLifeMonthlyPremium: number; nonLifeFirstPremium: number; nonLifeMonthlyInsurance: number;
  // 자동차
  autoCount: number; autoPremium: number;
  // 일반
  generalCount: number; generalPremium: number;
}

function emptyMetrics() {
  return {
    lifeCount: 0, lifeMonthlyPremium: 0, lifeFirstPremium: 0, lifeMonthlyInsurance: 0,
    nonLifeCount: 0, nonLifeMonthlyPremium: 0, nonLifeFirstPremium: 0, nonLifeMonthlyInsurance: 0,
    autoCount: 0, autoPremium: 0,
    generalCount: 0, generalPremium: 0,
  };
}

function addContract(agg: ReturnType<typeof emptyMetrics>, c: ContractMaster) {
  const isr = c.insuranceCompanyCode ?? '';
  const ct = c.contractType ?? '';
  const premium = c.firstPremium ?? 0;
  const monthlyP = calcMonthlyPremium(c);
  const monthlyIns = c.monthlyPremium ?? 0;

  if (ct === '자동차') {
    agg.autoCount++;
    agg.autoPremium += premium;
  } else if (ct === '일반') {
    agg.generalCount++;
    agg.generalPremium += premium;
  } else if (isr.startsWith('ISR1')) {
    agg.lifeCount++;
    agg.lifeFirstPremium += premium;
    agg.lifeMonthlyPremium += monthlyP;
    agg.lifeMonthlyInsurance += monthlyIns;
  } else if (isr.startsWith('ISR2')) {
    agg.nonLifeCount++;
    agg.nonLifeFirstPremium += premium;
    agg.nonLifeMonthlyPremium += monthlyP;
    agg.nonLifeMonthlyInsurance += monthlyIns;
  }
}

function mergeMetrics(target: ReturnType<typeof emptyMetrics>, source: ReturnType<typeof emptyMetrics>) {
  target.lifeCount += source.lifeCount; target.lifeMonthlyPremium += source.lifeMonthlyPremium;
  target.lifeFirstPremium += source.lifeFirstPremium; target.lifeMonthlyInsurance += source.lifeMonthlyInsurance;
  target.nonLifeCount += source.nonLifeCount; target.nonLifeMonthlyPremium += source.nonLifeMonthlyPremium;
  target.nonLifeFirstPremium += source.nonLifeFirstPremium; target.nonLifeMonthlyInsurance += source.nonLifeMonthlyInsurance;
  target.autoCount += source.autoCount; target.autoPremium += source.autoPremium;
  target.generalCount += source.generalCount; target.generalPremium += source.generalPremium;
}

// ── 사원별 계약 그룹핑 ──
function groupContractsByEmployee(contracts: ContractMaster[], isBonsa: boolean) {
  const map = new Map<string, ReturnType<typeof emptyMetrics>>();
  for (const c of contracts) {
    const empCode = isBonsa ? (c.collectionEmployeeCode ?? '') : (c.recruitEmployeeCode ?? '');
    if (!empCode) continue;
    let agg = map.get(empCode);
    if (!agg) {
      agg = emptyMetrics();
      map.set(empCode, agg);
    }
    addContract(agg, c);
  }
  return map;
}

// ── 조직키 함수 ──
function orgKeyFn(e: { buName: string; hqName: string; brName: string; ctName: string; tmName: string }, orgLevel: string): string {
  if (orgLevel === '사업단') return e.buName || '(미분류)';
  if (orgLevel === '본부') return `${e.buName}|${e.hqName || '(미분류)'}`;
  if (orgLevel === '지점') return `${e.buName}|${e.hqName}|${e.brName || '(미분류)'}`;
  if (orgLevel === '센터') return `${e.buName}|${e.hqName}|${e.brName}|${e.ctName || '(미분류)'}`;
  if (orgLevel === '팀') return `${e.buName}|${e.hqName}|${e.brName}|${e.ctName}|${e.tmName || '(미분류)'}`;
  return e.buName || '(미분류)';
}

// ── 조직 롤업 (재적/가동/가동율 포함) ──
function buildOrgRows(
  contractEmpMap: Map<string, ReturnType<typeof emptyMetrics>>,
  orgEmployees: OrgEmployee[],
  orgLevel: string,
): AggRow[] {
  if (orgLevel === 'FC') {
    const rows: AggRow[] = [];
    for (const emp of orgEmployees) {
      const agg = contractEmpMap.get(emp.employeeCode) ?? emptyMetrics();
      const isActive = contractEmpMap.has(emp.employeeCode);
      rows.push({
        buName: emp.buName, hqName: emp.hqName, brName: emp.brName,
        ctName: emp.ctName, tmName: emp.tmName,
        storeName: emp.employeeName, employeeCode: emp.employeeCode, employeeName: emp.employeeName,
        headCountTotal: 1, headCountActive: isActive ? 1 : 0,
        activeRate: isActive ? '100.0' : '0.0',
        ...agg,
      });
    }
    rows.sort((a, b) => a.buName.localeCompare(b.buName) || a.hqName.localeCompare(b.hqName) || (a.employeeName ?? '').localeCompare(b.employeeName ?? ''));
    return rows;
  }

  const orgGrouped = new Map<string, { total: Set<string>; active: Set<string>; metrics: ReturnType<typeof emptyMetrics> }>();

  for (const emp of orgEmployees) {
    const key = orgKeyFn(emp, orgLevel);
    let g = orgGrouped.get(key);
    if (!g) {
      g = { total: new Set(), active: new Set(), metrics: emptyMetrics() };
      orgGrouped.set(key, g);
    }
    g.total.add(emp.employeeCode);
    const empAgg = contractEmpMap.get(emp.employeeCode);
    if (empAgg) {
      g.active.add(emp.employeeCode);
      mergeMetrics(g.metrics, empAgg);
    }
  }

  // 계약은 있지만 orgEmployees에 없는 사원 → (미분류)
  for (const [empCode, empAgg] of contractEmpMap) {
    let found = false;
    for (const [, g] of orgGrouped) {
      if (g.total.has(empCode) || g.active.has(empCode)) { found = true; break; }
    }
    if (!found) {
      const fallbackKey = '(미분류)';
      let g = orgGrouped.get(fallbackKey);
      if (!g) {
        g = { total: new Set(), active: new Set(), metrics: emptyMetrics() };
        orgGrouped.set(fallbackKey, g);
      }
      g.active.add(empCode);
      mergeMetrics(g.metrics, empAgg);
    }
  }

  const rows: AggRow[] = [];
  for (const [key, g] of orgGrouped) {
    const parts = key.split('|');
    const total = g.total.size;
    const active = g.active.size;
    rows.push({
      buName: parts[0] || '',
      hqName: parts[1] || '',
      brName: parts[2] || '',
      ctName: parts[3] || '',
      tmName: parts[4] || '',
      storeName: parts[parts.length - 1] || '(미분류)',
      headCountTotal: total,
      headCountActive: active,
      activeRate: total > 0 ? (active / total * 100).toFixed(1) : '0.0',
      ...g.metrics,
    });
  }

  rows.sort((a, b) => a.buName.localeCompare(b.buName) || a.hqName.localeCompare(b.hqName) || a.storeName.localeCompare(b.storeName));
  return rows;
}

/** orgLevel에 따라 표시할 조직 컬럼 정의 */
const ALL_ORG_COLS = [
  { key: 'buName', label: '사업단', level: '사업단' },
  { key: 'hqName', label: '본부', level: '본부' },
  { key: 'brName', label: '지점', level: '지점' },
  { key: 'ctName', label: '센터(팀)', level: '센터' },
  { key: 'tmName', label: '팀', level: '팀' },
  { key: 'employeeName', label: '사원', level: 'FC' },
];

/** 보험료 컬럼 정의 (3단계 계층 헤더) */
const INSURANCE_COLUMNS = [
  {
    key: 'headCountGroup', label: '재적 및 가동',
    children: [
      { key: 'headCountTotal', label: '인원', width: 55, align: 'right' as const },
      { key: 'headCountActive', label: '가동', width: 55, align: 'right' as const },
      { key: 'activeRate', label: '가동율', width: 55, align: 'right' as const },
    ],
  },
  {
    key: 'lifeInsurance', label: '생명보험',
    children: [
      {
        key: 'life', label: '생보계',
        children: [
          { key: 'lifeCount', label: '건수', width: 45, align: 'right' as const },
          { key: 'lifeMonthlyPremium', label: '월납화보험료', width: 85, align: 'right' as const },
          { key: 'lifeFirstPremium', label: '초회보험료', width: 85, align: 'right' as const },
          { key: 'lifeMonthlyInsurance', label: '월납보험료', width: 85, align: 'right' as const },
        ],
      },
      {
        key: 'lifeDetail', label: '보종(장기)',
        children: [
          { key: 'lifeWholeLife', label: '종신', width: 65, align: 'right' as const },
          { key: 'lifeProtection', label: '보장', width: 65, align: 'right' as const },
          { key: 'lifeCi', label: 'CI', width: 55, align: 'right' as const },
          { key: 'lifeExecutive', label: '경영인정기', width: 75, align: 'right' as const },
          { key: 'lifeTerm', label: '정기', width: 55, align: 'right' as const },
          { key: 'lifeAnnuity', label: '연금', width: 55, align: 'right' as const },
          { key: 'lifeAnnuitySavings', label: '연금저축', width: 65, align: 'right' as const },
          { key: 'lifeVariableWholeLife', label: '변액종신', width: 65, align: 'right' as const },
          { key: 'lifeVul', label: 'VUL', width: 55, align: 'right' as const },
          { key: 'lifeVa', label: 'VA', width: 55, align: 'right' as const },
        ],
      },
    ],
  },
  {
    key: 'nonLifeInsurance', label: '손해보험',
    children: [
      {
        key: 'nonLife', label: '손보 장기계',
        children: [
          { key: 'nonLifeCount', label: '건수', width: 45, align: 'right' as const },
          { key: 'nonLifeMonthlyPremium', label: '월납화보험료', width: 85, align: 'right' as const },
          { key: 'nonLifeFirstPremium', label: '초회보험료', width: 85, align: 'right' as const },
          { key: 'nonLifeMonthlyInsurance', label: '월납보험료', width: 85, align: 'right' as const },
        ],
      },
      {
        key: 'nonLifeDetail', label: '보종(장기)',
        children: [
          { key: 'nonLifeProtection', label: '보장', width: 65, align: 'right' as const },
          { key: 'nonLifeAnnuity', label: '연금', width: 55, align: 'right' as const },
          { key: 'nonLifeProperty', label: '재물', width: 55, align: 'right' as const },
          { key: 'nonLifeSavings', label: '저축', width: 55, align: 'right' as const },
        ],
      },
      {
        key: 'auto', label: '자동차',
        children: [
          { key: 'autoCount', label: '건수', width: 45, align: 'right' as const },
          { key: 'autoPremium', label: '원수보험료', width: 85, align: 'right' as const },
        ],
      },
      {
        key: 'general', label: '일반',
        children: [
          { key: 'generalCount', label: '건수', width: 45, align: 'right' as const },
          { key: 'generalPremium', label: '원수보험료', width: 85, align: 'right' as const },
        ],
      },
    ],
  },
];

function getCurrentMonthRange() {
  const now = new Date();
  const start = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-01`;
  const end = new Date(now.getFullYear(), now.getMonth() + 1, 0);
  const endStr = `${end.getFullYear()}-${String(end.getMonth() + 1).padStart(2, '0')}-${String(end.getDate()).padStart(2, '0')}`;
  return { start, end: endStr };
}

export default function PerformanceSummary() {
  const [rawContracts, setRawContracts] = useState<ContractMaster[]>([]);
  const [orgEmployees, setOrgEmployees] = useState<OrgEmployee[]>([]);

  // Filter states
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const { start: _ds, end: _de } = getCurrentMonthRange();
  const [startDate, setStartDate] = useState(_ds);
  const [endDate, setEndDate] = useState(_de);
  const [orgLevel, setOrgLevel] = useState('사업단');
  const [contractStatus, setContractStatus] = useState('');
  const [employmentType, setEmploymentType] = useState('');
  const [productType, setProductType] = useState('');
  const [paymentMonthly, setPaymentMonthly] = useState(true);
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const insurerCompanyOptions = useMemo(() => {
    if (insurerType === '생보') return [{ label: '-전체-', value: '' }, ...LIFE_INSURANCE_OPTIONS];
    if (insurerType === '손보') return [{ label: '-전체-', value: '' }, ...NON_LIFE_INSURANCE_OPTIONS];
    return ALL_INSURANCE_OPTIONS;
  }, [insurerType]);
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [includeSubOrg, setIncludeSubOrg] = useState(false);

  const isBonsa = DATA_SOURCE === 'bonsa';

  // orgLevel에 따라 동적으로 조직 컬럼 결정
  const columns = useMemo(() => {
    const orgCols: any[] = [];
    for (const oc of ALL_ORG_COLS) {
      orgCols.push({ key: oc.key, label: oc.label, width: 90 });
      if (oc.level === orgLevel) break;
    }
    return [...orgCols, ...INSURANCE_COLUMNS];
  }, [orgLevel]);

  // ── 집계 데이터 (프론트 계산) ──
  const aggregatedData = useMemo(() => {
    if (rawContracts.length === 0 && orgEmployees.length === 0) return [];
    let filtered = rawContracts;
    if (employeeName) {
      filtered = filtered.filter((c) => {
        const name = isBonsa ? c.collectionEmployeeName : c.recruitEmployeeName;
        return name?.includes(employeeName);
      });
    }
    const contractEmpMap = groupContractsByEmployee(filtered, isBonsa);
    return buildOrgRows(contractEmpMap, orgEmployees, orgLevel);
  }, [rawContracts, orgEmployees, orgLevel, employeeName, isBonsa]);

  const fetchData = async () => {
    try {
      const sc = getStoreCode(orgValues);
      const [contractRes, empRes] = await Promise.all([
        statsApi.getPerformanceSummary({
          storeCode: sc,
          contractDateFrom: startDate || undefined,
          contractDateTo: endDate || undefined,
          insurerCode: insurerCode || undefined,
          insurerType: insurerType || undefined,
          contractStatus: contractStatus || undefined,
          employmentType: employmentType || undefined,
          productType: productType || undefined,
          paymentMethod: paymentMonthly ? '월납' : undefined,
          employeeCode: employeeCode || undefined,
          employeeName: employeeName || undefined,
          includeSubOrg: includeSubOrg ? 'Y' : undefined,
          dataSource: DATA_SOURCE,
        }),
        statsApi.getOrgEmployees({ storeCode: sc }),
      ]);
      const data = contractRes.data;
      const list: ContractMaster[] = Array.isArray(data) ? data : (data as any)?.content ?? [];
      setRawContracts(list);
      const emps: OrgEmployee[] = Array.isArray(empRes.data) ? empRes.data : [];
      setOrgEmployees(emps);
    } catch (error) {
      console.error('Failed to fetch performance summary:', error);
    }
  };

  const handleSearch = () => {
    fetchData();
  };

  const handleCsvDownload = () => {
    const flatCols = flattenColumns(columns);
    exportToCsv(aggregatedData, flatCols, '업적총괄');
  };
  const handleExcelDownload = () => {
    const flatCols = flattenColumns(columns);
    exportToExcel(aggregatedData, flatCols, '업적총괄');
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv onCsvDownload={handleCsvDownload} onExcelDownload={handleExcelDownload}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="조회기간"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당월', '전월', '전전월', '전체']}
          />
          <RadioFilter label="조직레벨" name="orgLevel" value={orgLevel} onChange={setOrgLevel} options={ORG_LEVEL_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="계약상태" value={contractStatus} onChange={setContractStatus} options={CONTRACT_STATUS_OPTIONS} />
          <SelectFilter label="재직구분" value={employmentType} onChange={setEmploymentType} options={EMPLOYEE_STATUS_OPTIONS} />
          <SelectFilter label="상품구분" value={productType} onChange={setProductType} options={PRODUCT_TYPE_OPTIONS} />
          <CheckboxFilter label="납입방법" checked={paymentMonthly} onChange={setPaymentMonthly} text="월납" />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="보험사" name="insurerType" value={insurerType} onChange={(v) => { setInsurerType(v); setInsurerCode(''); }} options={INSURER_TYPE_OPTIONS} />
          <SelectFilter label="" value={insurerCode} onChange={setInsurerCode} options={insurerCompanyOptions} width={140} disabled={insurerType === ''} />
          <TextFilter label="사번" value={employeeCode} onChange={setEmployeeCode} width={120} />
          <TextFilter label="" value={employeeName} onChange={setEmployeeName} width={120} />
          <CheckboxFilter label="" checked={includeSubOrg} onChange={setIncludeSubOrg} text="조직명포함(엑셀다운)" />
        </FilterRow>
      </FilterArea>

      <p className="warning-text">※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용</p>

      <DataTable columns={columns} data={aggregatedData} title="업적총괄" totalCount={aggregatedData.length} />
    </div>
  );
}
