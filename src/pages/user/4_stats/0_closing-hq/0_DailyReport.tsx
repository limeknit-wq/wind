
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
import { ALL_INSURANCE_OPTIONS, LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS } from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';
import type { ContractMaster } from '../../../../types';

const DATA_SOURCE = 'bonsa';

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

// ── 월납화보험료 계산 (detail table drill-down용) ──
const PAYMENT_CYCLE_DIVISOR: Record<string, number> = {
  '월납': 1, '2월납': 2, '3월납': 3, '6월납': 6,
  '연납': 12, '년납': 12, '일시납': 0,
};

function calcMonthlyPremium(c: ContractMaster): number {
  const premium = c.originalPremium ?? 0;
  const cycle = c.paymentCycle ?? '';
  const divisor = PAYMENT_CYCLE_DIVISOR[cycle];
  if (divisor === 0 || divisor === undefined) return 0; // 일시납/알수없음 -> 0
  return Math.round(premium / divisor);
}

// ── 서버 집계 행에서 합산할 숫자 필드 목록 ──
const NUMERIC_FIELDS = [
  'totalCount', 'totalMonthlyPremium', 'totalPremium', 'totalConverted',
  'protectionCount', 'protectionMonthlyPremium', 'protectionPremium',
  'savingsCount', 'savingsMonthlyPremium', 'savingsPremium',
  'longTermCount', 'longTermMonthlyPremium', 'longTermPremium',
  'generalCount', 'generalMonthlyPremium', 'generalPremium',
  'autoCount', 'autoMonthlyPremium', 'autoPremium',
  'etcCount', 'etcMonthlyPremium', 'etcPremium',
] as const;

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
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'subBranchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
];

const detailSumFields = ['_monthlyPremium', 'originalPremium', 'totalConvertedPremium', '_adjustedConverted'];

// ── 조직 레벨별 그룹핑 키/표시명 ──
function getGroupKey(row: any, orgLevel: string): string {
  const bu = row.buName ?? '';
  const hq = row.hqName ?? '';
  const br = row.brName ?? '';
  const ct = row.ctName ?? '';
  const tm = row.tmName ?? '';
  if (orgLevel === '사업단') return bu || '(미분류)';
  if (orgLevel === '본부') return `${bu}|${hq || '(미분류)'}`;
  if (orgLevel === '지점') return `${bu}|${hq}|${br || '(미분류)'}`;
  if (orgLevel === '센터') return `${bu}|${hq}|${br}|${ct || '(미분류)'}`;
  if (orgLevel === '팀') return `${bu}|${hq}|${br}|${ct}|${tm || '(미분류)'}`;
  return bu || '(미분류)';
}

function parseGroupKey(key: string): { buName: string; hqName: string; storeName: string } {
  const parts = key.split('|');
  return {
    buName: parts[0] || '',
    hqName: parts[1] || '',
    storeName: parts[parts.length - 1] || '(미분류)',
  };
}

export default function DailyReport() {
  // FC-level rows from server aggregation
  const [fcRows, setFcRows] = useState<any[]>([]);
  const [detailContracts, setDetailContracts] = useState<(ContractMaster & { _monthlyPremium: number; _adjustedConverted: number })[]>([]);

  // Filter states
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const now = new Date();
  const defaultStart = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-01`;
  const defaultEnd = (() => { const d = new Date(now.getFullYear(), now.getMonth() + 1, 0); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; })();
  const [startDate, setStartDate] = useState(defaultStart);
  const [endDate, setEndDate] = useState(defaultEnd);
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

  // ── 상단 집계 데이터 (서버 FC행 -> orgLevel별 그룹핑) ──
  const upperData = useMemo(() => {
    if (fcRows.length === 0) return [];

    // FC 레벨 -> 사원별 행 그대로 사용
    if (orgLevel === 'FC') {
      return fcRows.map((row) => ({
        ...row,
        storeName: row.employeeName ?? '',
        headCount: 1,
        totalAdjusted: 0,
        _employeeCodes: [row.employeeCode],
      })).sort((a: any, b: any) => (a.storeName ?? '').localeCompare(b.storeName ?? ''));
    }

    // 조직별 그룹핑
    const grouped = new Map<string, { sums: Record<string, number>; headCount: number; employeeCodes: string[] }>();

    for (const row of fcRows) {
      const key = getGroupKey(row, orgLevel);
      let g = grouped.get(key);
      if (!g) {
        const sums: Record<string, number> = {};
        for (const f of NUMERIC_FIELDS) sums[f] = 0;
        g = { sums, headCount: 0, employeeCodes: [] };
        grouped.set(key, g);
      }
      for (const f of NUMERIC_FIELDS) {
        g.sums[f] += (row[f] ?? 0);
      }
      g.headCount++;
      if (row.employeeCode) g.employeeCodes.push(row.employeeCode);
    }

    const rows: any[] = [];
    for (const [key, g] of grouped) {
      const { buName, hqName, storeName } = parseGroupKey(key);
      rows.push({
        buName,
        hqName,
        storeName,
        headCount: g.headCount,
        totalAdjusted: 0,
        ...g.sums,
        _employeeCodes: g.employeeCodes,
      });
    }

    // 사업단 레벨에서 미분류/타사업단 병합
    if (orgLevel === '사업단' && rows.length > 1) {
      const maxRow = rows.reduce((a, b) => (a.totalCount ?? 0) > (b.totalCount ?? 0) ? a : b);
      for (const row of rows) {
        if (row === maxRow) continue;
        for (const f of NUMERIC_FIELDS) {
          maxRow[f] = (maxRow[f] ?? 0) + (row[f] ?? 0);
        }
        maxRow.headCount += row.headCount;
        maxRow._employeeCodes = [...maxRow._employeeCodes, ...row._employeeCodes];
      }
      return [maxRow];
    }

    rows.sort((a, b) => (a.buName ?? '').localeCompare(b.buName ?? '') || (a.hqName ?? '').localeCompare(b.hqName ?? '') || (a.storeName ?? '').localeCompare(b.storeName ?? ''));
    return rows;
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
      const data = res.data;
      const list: any[] = Array.isArray(data) ? data : [];
      setFcRows(list);
    } catch (error) {
      console.error('Failed to fetch daily report aggregated:', error);
    }
  };

  const handleRowClick = useCallback(async (row: any) => {
    const employeeCodes: string[] = row._employeeCodes ?? [];

    // Org-level rows with multiple employees -> clear detail
    if (employeeCodes.length !== 1) {
      setDetailContracts([]);
      return;
    }

    // FC level -> fetch raw contracts for this employee
    try {
      const res = await statsApi.getDailyReportContracts({
        employeeCode: employeeCodes[0],
        contractDateFrom: startDate || undefined,
        contractDateTo: endDate || undefined,
        dataSource: DATA_SOURCE,
        paymentMethod: paymentMonthly ? '월납' : undefined,
        contractType: contractType || undefined,
        insurerType: insurerType || undefined,
        insurerCode: insurerCode || undefined,
      });
      const data = res.data;
      const contracts: ContractMaster[] = Array.isArray(data) ? data : (data as any)?.content ?? [];
      const enriched = contracts.map((c) => ({
        ...c,
        _monthlyPremium: calcMonthlyPremium(c),
        _adjustedConverted: Math.round((c.totalConvertedPremium ?? 0) * (c.adjustmentRate ?? 1)),
      }));
      setDetailContracts(enriched);
    } catch (error) {
      console.error('Failed to fetch detail contracts:', error);
      setDetailContracts([]);
    }
  }, [startDate, endDate, paymentMonthly, contractType, insurerType, insurerCode]);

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
        title="영업일보(인별,조직)"
        totalCount={upperData.length}
        onRowClick={(row) => handleRowClick(row)}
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
