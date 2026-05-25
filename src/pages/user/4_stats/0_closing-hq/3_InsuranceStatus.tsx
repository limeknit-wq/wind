
import { useState, useMemo, useEffect, useRef } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import {
  OrgFilter, InsurerFilter, DateRangeFilter, SelectFilter,
  CheckboxFilter, RadioFilter, SearchInput, getStoreCode,
} from '../../../../components/shared/FilterField';
import {
  CONTRACT_STATUS_OPTIONS, EMPLOYEE_STATUS_OPTIONS, PAYMENT_CYCLE_OPTIONS,
  INSURANCE_NAME_MAP,
} from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';
import { naturalCompare } from '../../../../utils/naturalCompare';
import type { ContractMaster } from '../../../../types/contract';

const DATA_SOURCE = 'bonsa';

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

/** txt 기준 조직 컬럼: 조직, 사업단, 본부, 지점, 센터(팀), 팀, 사원코드, 사원명 */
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

/** 손보 보험사 표시 순서 (MegaNet 원본 기준) */
const NON_LIFE_ISR_ORDER = [
  'ISR205', 'ISR207', 'ISR201', 'ISR206', 'ISR210', 'ISR202', 'ISR208',
  'ISR203', 'ISR209', 'ISR204', 'ISR212', 'ISR213', 'ISR211',
];

/** 납입주기 → 월납화 제수 */
const PAYMENT_DIVISOR: Record<string, number> = {
  '월납': 1, '2월납': 2, '3월납': 3, '6월납': 6, '연납': 12, '년납': 12,
};

function calcMonthlyPremium(c: ContractMaster): number {
  const premium = c.originalPremium || 0;
  const divisor = PAYMENT_DIVISOR[c.paymentCycle || ''];
  if (!divisor) return 0; // 일시납 등
  return Math.round(premium / divisor);
}

/** 본사DATA: 수금사원 기준 */
function getEmpCode(c: ContractMaster): string {
  return c.collectionEmployeeCode || '';
}
function getEmpName(c: ContractMaster): string {
  return c.collectionEmployeeName || '';
}

/** orgLevel별 그룹키 결정 */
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

/** orgLevel별 "조직" 컬럼 표시명 — MegaNet은 현재 레벨의 부모 레벨명을 표시 */
function getOrgName(c: ContractMaster, orgLevel: string): string {
  switch (orgLevel) {
    case 'FC': return c.teamName || c.centerName || c.subBranchName || '(미분류)';
    case '팀': return c.centerName || c.subBranchName || '(미분류)';
    case '센터': return c.subBranchName || '(미분류)';
    case '지점': return c.headquartersName || '(미분류)';
    case '본부': return c.businessUnitName || '(미분류)';
    case '사업단': default: return c.businessUnitName || '(미분류)';
  }
}

/** 계약 리스트 → 집계 행 생성 */
function aggregateContracts(contracts: ContractMaster[], orgLevel: string) {
  // 그룹핑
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

    // ISR별 집계
    const isrMap: Record<string, { count: number; monthlyPremium: number; firstPremium: number; converted: number }> = {};
    let totalCount = 0, totalMonthly = 0, totalFirst = 0, totalConverted = 0;
    let lifeCount = 0, lifeMonthly = 0, lifeFirst = 0, lifeConverted = 0;
    let nonLifeCount = 0, nonLifeMonthly = 0, nonLifeFirst = 0, nonLifeConverted = 0;

    for (const c of list) {
      const isr = c.insuranceCompanyCode || '';
      const monthly = calcMonthlyPremium(c);
      const firstP = c.originalPremium || 0;
      const converted = 0; // bonsa: 환산P 표시 안 함

      if (!isrMap[isr]) isrMap[isr] = { count: 0, monthlyPremium: 0, firstPremium: 0, converted: 0 };
      isrMap[isr].count++;
      isrMap[isr].monthlyPremium += monthly;
      isrMap[isr].firstPremium += firstP;
      isrMap[isr].converted += converted;

      totalCount++; totalMonthly += monthly; totalFirst += firstP; totalConverted += converted;
      if (isr.startsWith('ISR1')) {
        lifeCount++; lifeMonthly += monthly; lifeFirst += firstP; lifeConverted += converted;
      } else if (isr.startsWith('ISR2')) {
        nonLifeCount++; nonLifeMonthly += monthly; nonLifeFirst += firstP; nonLifeConverted += converted;
      }
    }

    // 조직레벨에 따라 하위 레벨 필드는 빈값 처리 (MegaNet 동일)
    const levels = ['사업단', '본부', '지점', '센터', '팀', 'FC'];
    const currentIdx = levels.indexOf(orgLevel);
    const row: any = {
      orgName: getOrgName(first, orgLevel),
      businessUnit: first.businessUnitName || '',
      headquartersName: currentIdx >= 1 ? (first.headquartersName || '') : '',
      branchName: currentIdx >= 2 ? (first.subBranchName || '') : '',
      centerName: currentIdx >= 3 ? (first.centerName || '') : '',
      teamName: currentIdx >= 4 ? (first.teamName || '') : '',
      employeeCode: orgLevel === 'FC' ? getEmpCode(first) : '',
      employeeName: orgLevel === 'FC' ? getEmpName(first) : '',
      totalCount, totalMonthlyPremium: totalMonthly, totalFirstPremium: totalFirst, totalConverted,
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

  // 정렬: 사업단 > 본부 > 조직명
  rows.sort((a, b) =>
    naturalCompare(a.businessUnit || '', b.businessUnit || '') ||
    naturalCompare(a.headquartersName || '', b.headquartersName || '') ||
    naturalCompare(a.orgName || '', b.orgName || '')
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
  const [rawContracts, setRawContracts] = useState<ContractMaster[]>([]);
  const [contractStatus, setContractStatus] = useState('C01');
  const [employmentType, setEmploymentType] = useState('');
  const [paymentMethod, setPaymentMethod] = useState('월납');
  const [productType, setProductType] = useState('장기');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [includeSubOrg, setIncludeSubOrg] = useState(false);
  const [hideEmptyColumns, setHideEmptyColumns] = useState(true);

  /** 손보 보험사인지 판별 */
  const isNonLife = (code: string) => code.startsWith('ISR2');

  /** 보험사 코드 배열 → 컬럼 정의 */
  const buildIsrColumns = (codes: string[]) =>
    codes.map((code) => ({
      key: `isr_${code}`,
      label: INSURANCE_NAME_MAP[code] || code,
      children: [
        { key: `isr_${code}_count`, label: '건수', width: 45, align: 'right' as const },
        { key: `isr_${code}_monthlyPremium`, label: '월납화보험료', width: 80, align: 'right' as const },
        { key: `isr_${code}_firstPremium`, label: '월초보험료', width: 80, align: 'right' as const },
        { key: `isr_${code}_converted`, label: isNonLife(code) ? '수정보험료' : '환산1', width: 70, align: 'right' as const },
      ],
    }));

  const isrColumns = useMemo(() => {
    const filterCodes = (codes: string[]) => {
      if (!hideEmptyColumns || flatData.length === 0) return codes;
      return codes.filter((code) => {
        const countKey = `isr_${code}_count`;
        const premiumKey = `isr_${code}_firstPremium`;
        return flatData.some((row) =>
          (row[countKey] && row[countKey] > 0) || (row[premiumKey] && row[premiumKey] > 0)
        );
      });
    };

    const result: any[] = [];

    if (insurerType === '' || insurerType === '전체') {
      result.push({
        key: 'totalSummary', label: '생손보 장기 실적합계',
        children: [
          { key: 'totalCount', label: '건수', width: 50, align: 'right' as const },
          { key: 'totalMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
          { key: 'totalFirstPremium', label: '월초보험료', width: 90, align: 'right' as const },
          { key: 'totalConverted', label: '환산1', width: 80, align: 'right' as const },
        ],
      });
      result.push({
        key: 'lifeSummary', label: '생보합계',
        children: [
          { key: 'lifeCount', label: '건수', width: 50, align: 'right' as const },
          { key: 'lifeMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
          { key: 'lifeFirstPremium', label: '월초보험료', width: 90, align: 'right' as const },
          { key: 'lifeConverted', label: '환산1', width: 80, align: 'right' as const },
        ],
      });
      result.push(...buildIsrColumns(filterCodes(LIFE_ISR_ORDER)));
      result.push({
        key: 'nonLifeSummary', label: '손보합계',
        children: [
          { key: 'nonLifeCount', label: '건수', width: 50, align: 'right' as const },
          { key: 'nonLifeMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
          { key: 'nonLifeFirstPremium', label: '월초보험료', width: 90, align: 'right' as const },
          { key: 'nonLifeConverted', label: '환산1', width: 80, align: 'right' as const },
        ],
      });
      result.push(...buildIsrColumns(filterCodes(NON_LIFE_ISR_ORDER)));
    } else if (insurerType === '생보') {
      result.push({
        key: 'lifeSummary', label: '생보합계',
        children: [
          { key: 'lifeCount', label: '건수', width: 50, align: 'right' as const },
          { key: 'lifeMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
          { key: 'lifeFirstPremium', label: '월초보험료', width: 90, align: 'right' as const },
          { key: 'lifeConverted', label: '환산1', width: 80, align: 'right' as const },
        ],
      });
      result.push(...buildIsrColumns(filterCodes(LIFE_ISR_ORDER)));
    } else if (insurerType === '손보') {
      result.push({
        key: 'nonLifeSummary', label: '손보합계',
        children: [
          { key: 'nonLifeCount', label: '건수', width: 50, align: 'right' as const },
          { key: 'nonLifeMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
          { key: 'nonLifeFirstPremium', label: '월초보험료', width: 90, align: 'right' as const },
          { key: 'nonLifeConverted', label: '환산1', width: 80, align: 'right' as const },
        ],
      });
      result.push(...buildIsrColumns(filterCodes(NON_LIFE_ISR_ORDER)));
    }

    return result;
  }, [insurerType, hideEmptyColumns, flatData]);

  const columns = useMemo(() => {
    // MegaNet: 모든 조직 컬럼 항상 표시 (하위 레벨은 빈값)
    const orgCols = ALL_ORG_COLS.map((oc) => ({
      key: oc.key,
      label: oc.label,
      width: oc.key === 'employeeCode' ? 80 : 90,
    }));
    return [...orgCols, ...isrColumns];
  }, [isrColumns]);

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
      console.log('[InsuranceStatus] contracts:', contracts.length, 'sample:', contracts[0]);
      setRawContracts(contracts);
      const rows = aggregateContracts(contracts, orgLevel);
      console.log('[InsuranceStatus] aggregated rows:', rows.length, 'sample:', rows[0]);
      setFlatData(rows);
    } catch (error) {
      console.error('Failed to fetch insurance status:', error);
    }
  };

  // 페이지 진입 시 기본 필터로 자동 조회 (MegaNet 동작)
  const initialLoad = useRef(false);
  useEffect(() => {
    if (!initialLoad.current) { initialLoad.current = true; fetchData(); }
  }, []); // eslint-disable-line react-hooks/exhaustive-deps

  // orgLevel 변경 시 재집계 (API 재호출 없이)
  useEffect(() => {
    if (rawContracts.length > 0) {
      const rows = aggregateContracts(rawContracts, orgLevel);
      setFlatData(rows);
    }
  }, [orgLevel, rawContracts]);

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
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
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
          <InsurerFilter typeValue={insurerType} companyValue={insurerCode} onTypeChange={setInsurerType} onCompanyChange={setInsurerCode} />
          <span className="filter-label">사번</span>
          <SearchInput
            value={employeeCode ? `${employeeCode} ${employeeName}` : ''}
            onChange={(v) => { setEmployeeCode(v); setEmployeeName(''); }}
            onSearch={() => setEmployeeDialogOpen(true)}
            placeholder="사번"
          />
          <CheckboxFilter label="" checked={includeSubOrg} onChange={setIncludeSubOrg} text="조직명포함(엑셀다운)" />
          <CheckboxFilter label="" checked={hideEmptyColumns} onChange={setHideEmptyColumns} text="빈 컬럼 숨기기" />
        </FilterRow>
      </FilterArea>

      <p className="warning-text">※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용</p>

      <BasicTable columns={columns} data={flatData} title="보험사별현황" totalCount={flatData.length} sortable />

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
