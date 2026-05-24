
import { useState, useMemo, useEffect, useRef } from 'react';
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
  CONTRACT_STATUS_OPTIONS, EMPLOYEE_STATUS_OPTIONS,
} from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';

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
    key: 'headCount', label: '재적 및 가동',
    children: [
      { key: 'headCountTotal', label: '인원', width: 55, align: 'right' as const },
      { key: 'headCountActive', label: '당월가동', width: 55, align: 'right' as const },
      { key: 'prevActive', label: '전월가동', width: 55, align: 'right' as const },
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
          { key: 'prevLifeCount', label: '전월건수', width: 55, align: 'right' as const },
          { key: 'prevLifeFirstPremium', label: '전월초회', width: 75, align: 'right' as const },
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
          { key: 'prevNonLifeCount', label: '전월건수', width: 55, align: 'right' as const },
          { key: 'prevNonLifeFirstPremium', label: '전월초회', width: 75, align: 'right' as const },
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
          { key: 'prevAutoCount', label: '전월건수', width: 55, align: 'right' as const },
          { key: 'prevAutoPremium', label: '전월보험료', width: 75, align: 'right' as const },
        ],
      },
      {
        key: 'general', label: '일반',
        children: [
          { key: 'generalCount', label: '건수', width: 45, align: 'right' as const },
          { key: 'generalPremium', label: '원수보험료', width: 85, align: 'right' as const },
          { key: 'prevGeneralCount', label: '전월건수', width: 55, align: 'right' as const },
          { key: 'prevGeneralPremium', label: '전월보험료', width: 75, align: 'right' as const },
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
  const [data, setData] = useState<any[]>([]);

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
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [includeSubOrg, setIncludeSubOrg] = useState(false);

  // 보험사별 보종 초회보험료 키 패턴 (백엔드에서 "교보생명_종신보험료" 형태)
  const INSURER_SUFFIX_LIFE = ['종신보험료','보장보험료','CI보험료','경영인정기보험료','정기보험료','연금보험료','연금저축보험료','변액종신보험료','VUL보험료','VA보험료'];
  const INSURER_SUFFIX_NONLIFE = ['연금보험료','저축보험료','보장보험료','재물보험료'];

  // 데이터에서 보험사별 동적 컬럼 추출
  const insurerColumns = useMemo(() => {
    if (data.length === 0) return [];
    // 모든 행에서 보험사_보종보험료 키 수집
    const insurerSet = new Map<string, Set<string>>();
    for (const row of data) {
      for (const key of Object.keys(row)) {
        const idx = key.lastIndexOf('_');
        if (idx < 0) continue;
        const suffix = key.substring(idx + 1);
        if (!suffix.endsWith('보험료')) continue;
        const insurerName = key.substring(0, idx);
        if (!insurerSet.has(insurerName)) insurerSet.set(insurerName, new Set());
        insurerSet.get(insurerName)!.add(suffix);
      }
    }
    const cols: any[] = [];
    for (const [insurerName, suffixes] of insurerSet) {
      const children: any[] = [];
      // 생보는 10개, 손보는 4개
      const suffixOrder = suffixes.size > 4 ? INSURER_SUFFIX_LIFE : INSURER_SUFFIX_NONLIFE;
      for (const s of suffixOrder) {
        if (suffixes.has(s)) {
          children.push({ key: `${insurerName}_${s}`, label: s.replace('보험료',''), width: 65, align: 'right' as const });
        }
      }
      if (children.length > 0) {
        cols.push({ key: `insurer_${insurerName}`, label: insurerName, children });
      }
    }
    return cols;
  }, [data]);

  // orgLevel에 따라 동적으로 조직 컬럼 결정
  const columns = useMemo(() => {
    const orgCols: any[] = [];
    for (const oc of ALL_ORG_COLS) {
      orgCols.push({ key: oc.key, label: oc.label, width: 90 });
      if (oc.level === orgLevel) break;
    }
    return [...orgCols, ...INSURANCE_COLUMNS, ...insurerColumns];
  }, [orgLevel, insurerColumns]);

  // 백엔드가 orgLevel 파라미터로 이미 해당 레벨만 집계 → 프론트 필터 불필요
  const filteredData = data;

  const extractList = (data: any): any[] => {
    if (Array.isArray(data)) return data;
    if (data?.content && Array.isArray(data.content)) return data.content;
    return [];
  };

  const fetchData = async () => {
    try {
      const res = await statsApi.getPerformanceSummary({
        storeCode: getStoreCode(orgValues),
        contractDateFrom: startDate || undefined,
        contractDateTo: endDate || undefined,
        insurerCode: insurerCode || undefined,
        insurerType: insurerType || undefined,
        orgLevel: orgLevel || undefined,
        contractStatus: contractStatus || undefined,
        employmentType: employmentType || undefined,
        productType: productType || undefined,
        paymentMethod: paymentMonthly ? '월납' : undefined,
        employeeCode: employeeCode || undefined,
        employeeName: employeeName || undefined,
        includeSubOrg: includeSubOrg ? 'Y' : undefined,
        dataSource: 'saeobdan',
      });
      const list = extractList(res.data);
      setData(list);
    } catch (error) {
      console.error('Failed to fetch performance summary:', error);
    }
  };

  // orgLevel 변경 시 데이터 있으면 자동 재조회
  const hasFetched = useRef(false);
  useEffect(() => {
    if (hasFetched.current) fetchData();
  }, [orgLevel]);

  const handleSearch = () => {
    hasFetched.current = true;
    fetchData();
  };

  const handleCsvDownload = () => {
    const flatCols = flattenColumns(columns);
    exportToCsv(filteredData, flatCols, '업적총괄');
  };
  const handleExcelDownload = () => {
    const flatCols = flattenColumns(columns);
    exportToExcel(filteredData, flatCols, '업적총괄');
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
          <SelectFilter label="상품구분" value={productType} onChange={setProductType} options={PRODUCT_TYPE_OPTIONS} />
          <CheckboxFilter label="납입방법" checked={paymentMonthly} onChange={setPaymentMonthly} text="월납" />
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
        </FilterRow>
      </FilterArea>

      <p className="warning-text">※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용</p>

      <DataTable columns={columns} data={filteredData} title="업적총괄" totalCount={filteredData.length} sortable />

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
