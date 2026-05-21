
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
  CONTRACT_STATUS_OPTIONS, EMPLOYEE_STATUS_OPTIONS, PAYMENT_CYCLE_OPTIONS,
  INSURANCE_NAME_MAP,
} from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';
import type { ContractMaster } from '../../../../types/contract';

const DATA_SOURCE = 'saeobdan';

const ORG_LEVEL_OPTIONS = [
  { label: '사업단', value: '사업단' },
  { label: '본부', value: '본부' },
  { label: '지점', value: '지점' },
  { label: '센터', value: '센터' },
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

/** txt 기준 조직 컬럼 */
const ALL_ORG_COLS = [
  { key: 'orgName', label: '조직', level: '*' },
  { key: 'businessUnit', label: '사업단', level: '사업단' },
  { key: 'headquartersName', label: '본부', level: '본부' },
  { key: 'branchName', label: '지점', level: '지점' },
  { key: 'centerName', label: '센터(팀)', level: '센터' },
  { key: 'teamName', label: '팀', level: '팀' },
  { key: 'employeeCode', label: '사원코드', level: 'FC' },
  { key: 'employeeName', label: '사원명', level: 'FC' },
];

/** txt 기준 생보 보험사 표시 순서 */
const LIFE_ISR_ORDER = [
  'ISR107', 'ISR106', 'ISR102', 'ISR103', 'ISR111', 'ISR108', 'ISR101',
  'ISR105', 'ISR112', 'ISR109', 'ISR104', 'ISR114', 'ISR110', 'ISR116',
  'ISR126', 'ISR113', 'ISR122', 'ISR119', 'ISR118', 'ISR121', 'ISR120', 'ISR124', 'ISR117',
];

/** 손보 보험사 표시 순서 */
const NON_LIFE_ISR_ORDER = [
  'ISR201', 'ISR202', 'ISR203', 'ISR204', 'ISR205', 'ISR206', 'ISR207',
  'ISR208', 'ISR209', 'ISR210', 'ISR211', 'ISR212', 'ISR213',
];

const ISR_DISPLAY_ORDER = [...LIFE_ISR_ORDER, ...NON_LIFE_ISR_ORDER];

/** 납입주기 → 월납화 제수 */
const PAYMENT_DIVISOR: Record<string, number> = {
  '월납': 1, '2월납': 2, '3월납': 3, '6월납': 6, '연납': 12, '년납': 12,
};

function calcMonthlyPremium(c: ContractMaster): number {
  const premium = c.originalPremium || 0;
  const divisor = PAYMENT_DIVISOR[c.paymentCycle || ''];
  if (!divisor) return 0;
  return Math.round(premium / divisor);
}

/** 사업단DATA: 모집사원 기준 */
function getEmpCode(c: ContractMaster): string {
  return c.recruitEmployeeCode || '';
}
function getEmpName(c: ContractMaster): string {
  return c.recruitEmployeeName || '';
}

function getOrgKey(c: ContractMaster, orgLevel: string): string {
  switch (orgLevel) {
    case 'FC': return getEmpCode(c);
    case '팀': return `${c.businessUnitName || ''}|${c.headquartersName || ''}|${c.subBranchName || ''}|${c.centerName || ''}|${c.teamName || '(미분류)'}`;
    case '센터': return `${c.businessUnitName || ''}|${c.headquartersName || ''}|${c.subBranchName || ''}|${c.centerName || '(미분류)'}`;
    case '지점': return `${c.businessUnitName || ''}|${c.headquartersName || ''}|${c.subBranchName || '(미분류)'}`;
    case '본부': return `${c.businessUnitName || ''}|${c.headquartersName || '(미분류)'}`;
    case '사업단': default: return c.businessUnitName || '(미분류)';
  }
}

function getOrgName(c: ContractMaster, orgLevel: string): string {
  switch (orgLevel) {
    case 'FC': return getEmpName(c);
    case '팀': return c.teamName || '(미분류)';
    case '센터': return c.centerName || '(미분류)';
    case '지점': return c.subBranchName || '(미분류)';
    case '본부': return c.headquartersName || '(미분류)';
    case '사업단': default: return c.businessUnitName || '(미분류)';
  }
}

function aggregateContracts(contracts: ContractMaster[], orgLevel: string) {
  const groups = new Map<string, ContractMaster[]>();
  for (const c of contracts) {
    if (!getEmpCode(c)) continue;
    const key = getOrgKey(c, orgLevel);
    if (!key) continue;
    if (!groups.has(key)) groups.set(key, []);
    groups.get(key)!.push(c);
  }

  const rows: any[] = [];
  for (const [, list] of groups) {
    const first = list[0];
    const isrMap: Record<string, { count: number; monthlyPremium: number; firstPremium: number; converted: number }> = {};
    let lifeCount = 0, lifeMonthly = 0, lifeFirst = 0, lifeConverted = 0;
    let nonLifeCount = 0, nonLifeMonthly = 0, nonLifeFirst = 0, nonLifeConverted = 0;

    for (const c of list) {
      const isr = c.insuranceCompanyCode || '';
      const monthly = calcMonthlyPremium(c);
      const firstP = c.originalPremium || 0;
      const converted = c.totalConvertedPremium || 0; // saeobdan: 환산P 표시

      if (!isrMap[isr]) isrMap[isr] = { count: 0, monthlyPremium: 0, firstPremium: 0, converted: 0 };
      isrMap[isr].count++;
      isrMap[isr].monthlyPremium += monthly;
      isrMap[isr].firstPremium += firstP;
      isrMap[isr].converted += converted;

      if (isr.startsWith('ISR1')) {
        lifeCount++; lifeMonthly += monthly; lifeFirst += firstP; lifeConverted += converted;
      } else if (isr.startsWith('ISR2')) {
        nonLifeCount++; nonLifeMonthly += monthly; nonLifeFirst += firstP; nonLifeConverted += converted;
      }
    }

    const row: any = {
      orgName: getOrgName(first, orgLevel),
      businessUnit: first.businessUnitName || '',
      headquartersName: first.headquartersName || '',
      branchName: first.subBranchName || '',
      centerName: first.centerName || '',
      teamName: first.teamName || '',
      employeeCode: orgLevel === 'FC' ? getEmpCode(first) : '',
      employeeName: orgLevel === 'FC' ? getEmpName(first) : '',
      lifeCount, lifeMonthlyPremium: lifeMonthly, lifeFirstPremium: lifeFirst, lifeConverted,
      nonLifeCount, nonLifeMonthlyPremium: nonLifeMonthly, nonLifeFirstPremium: nonLifeFirst, nonLifeConverted,
    };

    for (const [code, metrics] of Object.entries(isrMap)) {
      row[`isr_${code}_count`] = metrics.count;
      row[`isr_${code}_monthlyPremium`] = metrics.monthlyPremium;
      row[`isr_${code}_firstPremium`] = metrics.firstPremium;
      row[`isr_${code}_converted`] = metrics.converted;
    }

    rows.push(row);
  }

  rows.sort((a, b) =>
    (a.businessUnit || '').localeCompare(b.businessUnit || '') ||
    (a.headquartersName || '').localeCompare(b.headquartersName || '') ||
    (a.orgName || '').localeCompare(b.orgName || '')
  );

  return rows;
}

export default function InsuranceStatus() {
  const [flatData, setFlatData] = useState<any[]>([]);

  // Filter states
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const _now = new Date();
  const [startDate, setStartDate] = useState(`${_now.getFullYear()}-${String(_now.getMonth() + 1).padStart(2, '0')}-01`);
  const [endDate, setEndDate] = useState(() => { const d = new Date(_now.getFullYear(), _now.getMonth() + 1, 0); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; });
  const [orgLevel, setOrgLevel] = useState('사업단');
  const [contractStatus, setContractStatus] = useState('');
  const [employmentType, setEmploymentType] = useState('');
  const [paymentMethod, setPaymentMethod] = useState('');
  const [productType, setProductType] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const insurerCompanyOptions = useMemo(() => {
    if (insurerType === '생보') return [{ label: '-전체-', value: '' }, ...LIFE_INSURANCE_OPTIONS];
    if (insurerType === '손보') return [{ label: '-전체-', value: '' }, ...NON_LIFE_INSURANCE_OPTIONS];
    return ALL_INSURANCE_OPTIONS;
  }, [insurerType]);
  const [employeeCode, setEmployeeCode] = useState('');
  const [includeSubOrg, setIncludeSubOrg] = useState(false);
  const [hideEmptyColumns, setHideEmptyColumns] = useState(true);

  const isrColumns = useMemo(() => {
    let codes: string[];
    if (insurerType === '생보') codes = LIFE_ISR_ORDER;
    else if (insurerType === '손보') codes = NON_LIFE_ISR_ORDER;
    else codes = ISR_DISPLAY_ORDER;

    if (hideEmptyColumns && flatData.length > 0) {
      codes = codes.filter((code) => {
        const countKey = `isr_${code}_count`;
        const premiumKey = `isr_${code}_firstPremium`;
        return flatData.some((row) =>
          (row[countKey] && row[countKey] > 0) || (row[premiumKey] && row[premiumKey] > 0)
        );
      });
    }

    return codes.map((code) => ({
      key: `isr_${code}`,
      label: INSURANCE_NAME_MAP[code] || code,
      children: [
        { key: `isr_${code}_count`, label: '건수', width: 45, align: 'right' as const },
        { key: `isr_${code}_monthlyPremium`, label: '월납화보험료', width: 80, align: 'right' as const },
        { key: `isr_${code}_firstPremium`, label: '월초보험료', width: 80, align: 'right' as const },
        { key: `isr_${code}_converted`, label: '환산1', width: 70, align: 'right' as const },
      ],
    }));
  }, [insurerType, hideEmptyColumns, flatData]);

  const columns = useMemo(() => {
    const orgCols: any[] = [];
    for (const oc of ALL_ORG_COLS) {
      if (oc.level === '*') {
        orgCols.push({ key: oc.key, label: oc.label, width: 90 });
        continue;
      }
      orgCols.push({ key: oc.key, label: oc.label, width: oc.key === 'employeeCode' ? 80 : 90 });
      if (oc.level === orgLevel && oc.key !== 'employeeCode') break;
    }

    const summaryColumns = [
      {
        key: 'lifeSummary', label: '생보합계',
        children: [
          { key: 'lifeCount', label: '건수', width: 50, align: 'right' as const },
          { key: 'lifeMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
          { key: 'lifeFirstPremium', label: '월초보험료', width: 90, align: 'right' as const },
          { key: 'lifeConverted', label: '환산1', width: 80, align: 'right' as const },
        ],
      },
    ];

    return [...orgCols, ...summaryColumns, ...isrColumns];
  }, [isrColumns, orgLevel]);

  const fetchData = async () => {
    try {
      const res = await statsApi.getInsuranceStatusContracts({
        storeCode: getStoreCode(orgValues),
        contractDateFrom: startDate || undefined,
        contractDateTo: endDate || undefined,
        insurerCode: insurerCode || undefined,
        insurerType: insurerType || undefined,
        contractStatus: contractStatus || undefined,
        paymentMethod: paymentMethod || undefined,
        productType: productType || undefined,
        employeeCode: employeeCode || undefined,
        dataSource: DATA_SOURCE,
      });
      const contracts: ContractMaster[] = res.data || [];
      const rows = aggregateContracts(contracts, orgLevel);
      setFlatData(rows);
    } catch (error) {
      console.error('Failed to fetch insurance status:', error);
    }
  };

  const handleSearch = () => { fetchData(); };

  const handleCsvDownload = () => {
    const flatCols = flattenColumns(columns);
    exportToCsv(flatData, flatCols, '보험사별현황');
  };
  const handleExcelDownload = () => {
    const flatCols = flattenColumns(columns);
    exportToExcel(flatData, flatCols, '보험사별현황');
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
          <SelectFilter label="납입방법" value={paymentMethod} onChange={setPaymentMethod} options={PAYMENT_CYCLE_OPTIONS} />
          <SelectFilter label="상품구분" value={productType} onChange={setProductType} options={PRODUCT_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="보험사" name="insurerType" value={insurerType} onChange={(v) => { setInsurerType(v); setInsurerCode(''); }} options={INSURER_TYPE_OPTIONS} />
          <SelectFilter label="" value={insurerCode} onChange={setInsurerCode} options={insurerCompanyOptions} width={140} disabled={insurerType === ''} />
          <TextFilter label="사번" value={employeeCode} onChange={setEmployeeCode} width={120} />
          <CheckboxFilter label="" checked={includeSubOrg} onChange={setIncludeSubOrg} text="조직명포함(엑셀다운)" />
          <CheckboxFilter label="" checked={hideEmptyColumns} onChange={setHideEmptyColumns} text="빈 컬럼 숨기기" />
        </FilterRow>
      </FilterArea>

      <p className="warning-text">※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용</p>

      <DataTable columns={columns} data={flatData} title="보험사별현황" totalCount={flatData.length} />
    </div>
  );
}
