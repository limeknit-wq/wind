
import { useState, useMemo, useCallback } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter, DateRangeFilter, SelectFilter,
  CheckboxFilter, RadioFilter, SearchInput, getStoreCode,
} from '../../../../components/shared/FilterField';
import { ALL_INSURANCE_OPTIONS, LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS } from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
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

// ── 월납화보험료 계산 (detail table용) ──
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

// ── 서버 집계 FC행 타입 ──
interface ServerFCRow {
  employeeCode: string;
  employeeName: string;
  buName: string;
  hqName: string;
  brName: string;
  ctName: string;
  tmName: string;
  totalCount: number; totalMonthlyPremium: number; totalPremium: number; totalConverted: number;
  protectionCount: number; protectionMonthlyPremium: number; protectionPremium: number;
  savingsCount: number; savingsMonthlyPremium: number; savingsPremium: number;
  longTermCount: number; longTermMonthlyPremium: number; longTermPremium: number;
  generalCount: number; generalMonthlyPremium: number; generalPremium: number;
  autoCount: number; autoMonthlyPremium: number; autoPremium: number;
  etcCount: number; etcMonthlyPremium: number; etcPremium: number;
}

// ── 표시용 집계 행 ──
interface AggRow {
  buName: string;
  hqName: string;
  brName: string;
  ctName: string;
  tmName: string;
  storeName: string;
  employeeCode?: string;
  employeeName?: string;
  headCount: number;
  totalCount: number; totalMonthlyPremium: number; totalPremium: number; totalConverted: number; totalAdjusted: number;
  protectionCount: number; protectionMonthlyPremium: number; protectionPremium: number;
  savingsCount: number; savingsMonthlyPremium: number; savingsPremium: number;
  longTermCount: number; longTermMonthlyPremium: number; longTermPremium: number;
  generalCount: number; generalMonthlyPremium: number; generalPremium: number;
  etcCount: number; etcMonthlyPremium: number; etcPremium: number;
  _employeeCodes: string[];
}

const NUMERIC_FIELDS = [
  'totalCount', 'totalMonthlyPremium', 'totalPremium', 'totalConverted', 'totalAdjusted',
  'protectionCount', 'protectionMonthlyPremium', 'protectionPremium',
  'savingsCount', 'savingsMonthlyPremium', 'savingsPremium',
  'longTermCount', 'longTermMonthlyPremium', 'longTermPremium',
  'generalCount', 'generalMonthlyPremium', 'generalPremium',
  'etcCount', 'etcMonthlyPremium', 'etcPremium',
] as const;

function serverRowToAggRow(row: ServerFCRow): AggRow {
  return {
    buName: row.buName ?? '',
    hqName: row.hqName ?? '',
    brName: row.brName ?? '',
    ctName: row.ctName ?? '',
    tmName: row.tmName ?? '',
    storeName: row.employeeName ?? '',
    employeeCode: row.employeeCode,
    employeeName: row.employeeName,
    headCount: 1,
    totalCount: row.totalCount ?? 0,
    totalMonthlyPremium: row.totalMonthlyPremium ?? 0,
    totalPremium: row.totalPremium ?? 0,
    totalConverted: row.totalConverted ?? 0,
    totalAdjusted: 0,
    protectionCount: row.protectionCount ?? 0,
    protectionMonthlyPremium: row.protectionMonthlyPremium ?? 0,
    protectionPremium: row.protectionPremium ?? 0,
    savingsCount: row.savingsCount ?? 0,
    savingsMonthlyPremium: row.savingsMonthlyPremium ?? 0,
    savingsPremium: row.savingsPremium ?? 0,
    longTermCount: row.longTermCount ?? 0,
    longTermMonthlyPremium: row.longTermMonthlyPremium ?? 0,
    longTermPremium: row.longTermPremium ?? 0,
    // general = auto + general from server (server splits auto separately)
    generalCount: (row.generalCount ?? 0) + (row.autoCount ?? 0),
    generalMonthlyPremium: (row.generalMonthlyPremium ?? 0) + (row.autoMonthlyPremium ?? 0),
    generalPremium: (row.generalPremium ?? 0) + (row.autoPremium ?? 0),
    etcCount: row.etcCount ?? 0,
    etcMonthlyPremium: row.etcMonthlyPremium ?? 0,
    etcPremium: row.etcPremium ?? 0,
    _employeeCodes: [row.employeeCode],
  };
}

function mergeAggRow(target: AggRow, source: AggRow) {
  for (const f of NUMERIC_FIELDS) {
    (target as any)[f] += (source as any)[f];
  }
  target.headCount += source.headCount;
  target._employeeCodes.push(...source._employeeCodes);
}

function buildOrgRows(fcRows: AggRow[], orgLevel: string): AggRow[] {
  if (orgLevel === 'FC') {
    return [...fcRows].sort((a, b) => (a.storeName ?? '').localeCompare(b.storeName ?? ''));
  }

  const keyFn = (r: AggRow): string => {
    if (orgLevel === '사업단') return r.buName || '(미분류)';
    if (orgLevel === '본부') return `${r.buName}|${r.hqName || '(미분류)'}`;
    if (orgLevel === '지점') return `${r.buName}|${r.hqName}|${r.brName || '(미분류)'}`;
    if (orgLevel === '센터') return `${r.buName}|${r.hqName}|${r.brName}|${r.ctName || '(미분류)'}`;
    if (orgLevel === '팀') return `${r.buName}|${r.hqName}|${r.brName}|${r.ctName}|${r.tmName || '(미분류)'}`;
    return r.buName || '(미분류)';
  };

  const parseKey = (key: string): { buName: string; hqName: string; storeName: string } => {
    const parts = key.split('|');
    return {
      buName: parts[0] || '',
      hqName: parts[1] || '',
      storeName: parts[parts.length - 1] || '(미분류)',
    };
  };

  const grouped = new Map<string, AggRow>();
  for (const r of fcRows) {
    const key = keyFn(r);
    const existing = grouped.get(key);
    if (!existing) {
      const { buName, hqName, storeName } = parseKey(key);
      const clone: AggRow = { ...r, buName, hqName, storeName, employeeCode: undefined, employeeName: undefined, brName: r.brName, ctName: r.ctName, tmName: r.tmName, _employeeCodes: [...r._employeeCodes] };
      grouped.set(key, clone);
    } else {
      mergeAggRow(existing, r);
    }
  }

  const rows = Array.from(grouped.values());

  // 사업단 레벨에서 미분류/타사업단 병합
  if (orgLevel === '사업단' && rows.length > 1) {
    const maxRow = rows.reduce((a, b) => a.totalCount > b.totalCount ? a : b);
    for (const row of rows) {
      if (row === maxRow) continue;
      mergeAggRow(maxRow, row);
    }
    return [maxRow];
  }

  rows.sort((a, b) => a.buName.localeCompare(b.buName) || a.hqName.localeCompare(b.hqName) || a.storeName.localeCompare(b.storeName));
  return rows;
}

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

const orgColumns = [
  { key: 'buName', label: '사업단', width: 120 },
  { key: 'hqName', label: '본부', width: 120 },
  ...dataGroups,
];

const detailColumns = [
  { key: 'policyNumber', label: '증권번호', width: 110 },
  { key: 'recruitEmployeeName', label: '모집사원명', width: 90 },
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
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'subBranchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
];

const detailSumFields = ['_monthlyPremium', 'originalPremium', 'totalConvertedPremium', '_adjustedConverted'];

export default function DailyReport() {
  // Server-aggregated FC rows
  const [fcRows, setFcRows] = useState<AggRow[]>([]);
  // Detail contracts for drill-down
  const [detailContracts, setDetailContracts] = useState<(ContractMaster & { _monthlyPremium: number; _adjustedConverted: number })[]>([]);

  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const _now = new Date();
  const [startDate, setStartDate] = useState(`${_now.getFullYear()}-${String(_now.getMonth() + 1).padStart(2, '0')}-01`);
  const [endDate, setEndDate] = useState(() => { const d = new Date(_now.getFullYear(), _now.getMonth() + 1, 0); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; });
  const [paymentMonthly, setPaymentMonthly] = useState(false);
  const [orgLevel, setOrgLevel] = useState('사업단');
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

  // ── 상단 집계 데이터 (서버 FC행을 조직레벨별로 그룹핑) ──
  const upperData = useMemo(() => {
    if (fcRows.length === 0) return [];
    return buildOrgRows(fcRows, orgLevel);
  }, [fcRows, orgLevel]);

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
      const res = await statsApi.getDailyReportAggregated(params);
      const data: ServerFCRow[] = Array.isArray(res.data) ? res.data : [];
      setFcRows(data.map(serverRowToAggRow));
    } catch (error) {
      console.error('Failed to fetch daily report aggregated:', error);
    }
  };

  const handleRowClick = useCallback(async (row: AggRow) => {
    // Only allow drill-down on FC-level rows (single employee)
    if (!row.employeeCode) return;

    try {
      const res = await statsApi.getDailyReportContracts({
        employeeCode: row.employeeCode,
        contractDateFrom: startDate || undefined,
        contractDateTo: endDate || undefined,
        dataSource: DATA_SOURCE,
      });
      const data = res.data;
      const list: ContractMaster[] = Array.isArray(data) ? data : (data as any)?.content ?? [];
      const enriched = list.map((c) => ({
        ...c,
        _monthlyPremium: calcMonthlyPremium(c),
        _adjustedConverted: Math.round((c.totalConvertedPremium ?? 0) * (c.adjustmentRate ?? 1)),
      }));
      setDetailContracts(enriched);
    } catch (error) {
      console.error('Failed to fetch detail contracts:', error);
    }
  }, [startDate, endDate]);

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
            quickButtons={['당월', '전월', '전전월', '전체']}
          />
          <CheckboxFilter label="납입방법" checked={paymentMonthly} onChange={setPaymentMonthly} text="월납" />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="조직레벨" name="orgLevel" value={orgLevel} onChange={setOrgLevel} options={ORG_LEVEL_OPTIONS} />
          <RadioFilter label="계약구분" name="contractType" value={contractType} onChange={setContractType} options={CONTRACT_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="보험사" name="insurerType" value={insurerType} onChange={(v) => { setInsurerType(v); setInsurerCode(''); }} options={INSURER_TYPE_OPTIONS} />
          <SelectFilter label="" value={insurerCode} onChange={setInsurerCode} options={insurerCompanyOptions} width={140} disabled={insurerType === ''} />
          <SearchInput value={employeeCode ? `${employeeCode} ${employeeName}` : ''} onChange={(v: string) => { if (!v) { setEmployeeCode(''); setEmployeeName(''); } else { setEmployeeName(v); } }} placeholder="사원" onSearch={() => setEmployeeDialogOpen(true)} />
          <CheckboxFilter label="" checked={includeSubOrg} onChange={setIncludeSubOrg} text="조직포함(엑셀다운)" />
        </FilterRow>
      </FilterArea>

      <p className="warning-text">※ 통계관리 메뉴 '월납화보험료' 일시납 합산체외 적용</p>

      <DataTable
        columns={orgColumns}
        data={upperData}
        title="영업일보(인별,조직)"
        totalCount={upperData.length}
        onRowClick={(row) => handleRowClick(row as AggRow)}
      />
      <DataTable
        columns={detailColumns}
        data={detailContracts}
        footerData={detailFooter}
        title="영업일보 상세"
        totalCount={detailContracts.length}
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
