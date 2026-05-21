
import { useState, useMemo } from 'react';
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
import {
  ALL_INSURANCE_OPTIONS, LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS,
  CONTRACT_STATUS_OPTIONS, EMPLOYEE_STATUS_OPTIONS, PAYMENT_CYCLE_OPTIONS,
  INSURANCE_NAME_MAP,
} from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';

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

/** storeLevel → orgLevel 매핑 */
const STORE_LEVEL_TO_ORG: Record<number, string> = {
  1: '사업단', 2: '본부', 4: '지점', 5: '센터', 7: 'FC',
};

/** orgLevel → storeLevel 매핑 */
const ORG_TO_STORE_LEVEL: Record<string, number> = {
  '사업단': 1, '본부': 2, '지점': 4, '센터': 5, '팀': 5, 'FC': 7,
};

/** 서버 응답 행 → 프론트 flat row 변환 */
function flattenServerRow(row: any): Record<string, any> {
  const level = row.storeLevel as number;
  const orgType = STORE_LEVEL_TO_ORG[level] || '';

  // orgName: FC면 사원명, 아니면 해당 조직레벨 명
  let orgName = '';
  if (level === 7) orgName = row.employeeName || '';
  else if (level === 5) orgName = row.centerName || '';
  else if (level === 4) orgName = row.branchName || '';
  else if (level === 2) orgName = row.headquartersName || '';
  else if (level === 1) orgName = row.businessUnit || '';

  const flat: Record<string, any> = {
    storeLevel: level,
    orgType,
    orgName,
    businessUnit: row.businessUnit || '',
    headquartersName: row.headquartersName || '',
    branchName: row.branchName || '',
    centerName: row.centerName || '',
    teamName: row.centerName || '', // 팀=센터 in current data
    employeeCode: level === 7 ? (row.employeeCode || '') : '',
    employeeName: level === 7 ? (row.employeeName || '') : '',
    totalCount: row.totalCount || 0,
    totalMonthlyPremium: row.totalMonthlyPremium || 0,
    totalFirstPremium: row.totalFirstPremium || 0,
    totalConverted: row.totalConverted || 0,
    lifeCount: row.lifeCount || 0,
    lifeMonthlyPremium: row.lifeMonthlyPremium || 0,
    lifeFirstPremium: row.lifeFirstPremium || 0,
    lifeConverted: row.lifeConverted || 0,
    nonLifeCount: row.nonLifeCount || 0,
    nonLifeMonthlyPremium: row.nonLifeMonthlyPremium || 0,
    nonLifeFirstPremium: row.nonLifeFirstPremium || 0,
    nonLifeConverted: row.nonLifeConverted || 0,
  };

  // Flatten insuranceData map into isr_${code}_* columns
  if (row.insuranceData) {
    for (const [code, data] of Object.entries(row.insuranceData)) {
      const d = data as any;
      flat[`isr_${code}_count`] = d.count || 0;
      flat[`isr_${code}_monthlyPremium`] = d.monthlyPremium || 0;
      flat[`isr_${code}_firstPremium`] = d.firstPremium || 0;
      flat[`isr_${code}_converted`] = d.converted || 0;
    }
  }

  return flat;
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
    const orgCols: any[] = [];
    for (const oc of ALL_ORG_COLS) {
      if (oc.level === '*') {
        orgCols.push({ key: oc.key, label: oc.label, width: 90 });
        continue;
      }
      orgCols.push({ key: oc.key, label: oc.label, width: oc.key === 'employeeCode' ? 80 : 90 });
      if (oc.level === orgLevel && oc.key !== 'employeeCode') break;
    }
    return [...orgCols, ...isrColumns];
  }, [isrColumns, orgLevel]);

  const fetchData = async () => {
    try {
      const targetLevel = ORG_TO_STORE_LEVEL[orgLevel] ?? 1;
      const res = await statsApi.getInsuranceStatusAggregated({
        storeCode: getStoreCode(orgValues),
        contractDateFrom: startDate || undefined,
        contractDateTo: endDate || undefined,
        insurerCode: insurerCode || undefined,
        insurerType: insurerType || undefined,
        contractStatus: contractStatus || undefined,
        paymentMethod: paymentMethod || undefined,
        productType: productType || undefined,
        employeeCode: employeeCode || undefined,
        employmentType: employmentType || undefined,
        dataSource: DATA_SOURCE,
      });
      const aggregatedRows: any[] = Array.isArray(res.data) ? res.data : [];
      // Filter to selected orgLevel and flatten
      const rows = aggregatedRows
        .filter((row) => row.storeLevel === targetLevel)
        .map(flattenServerRow);
      // Sort: 사업단 > 본부 > orgName
      rows.sort((a, b) =>
        (a.businessUnit || '').localeCompare(b.businessUnit || '') ||
        (a.headquartersName || '').localeCompare(b.headquartersName || '') ||
        (a.orgName || '').localeCompare(b.orgName || '')
      );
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

      <DataTable columns={columns} data={flatData} title="보험사별현황" totalCount={flatData.length} />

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
