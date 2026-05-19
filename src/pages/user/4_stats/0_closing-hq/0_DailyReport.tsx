
import { useState, useMemo } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import {
  OrgFilter, DateRangeFilter, SelectFilter, TextFilter,
  CheckboxFilter, RadioFilter, SearchInput, getStoreCode,
} from '../../../../components/shared/FilterField';
import { ALL_INSURANCE_OPTIONS, LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS } from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';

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
  { key: 'storeName', label: '사업단', width: 120 },
  ...dataGroups,
];

const detailColumns = [
  { key: 'policyNo', label: '증권번호', width: 110 },
  { key: 'collectorName', label: '수금사원명', width: 90 },
  { key: 'insurerName', label: '보험사명', width: 90 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'productType', label: '상품종류', width: 80 },
  { key: 'monthlyPremium', label: '월납화보험료', width: 100, align: 'right' as const },
  { key: 'paidPremium', label: '납입보험료', width: 100, align: 'right' as const },
  { key: 'convertedPremium', label: '환산보험료', width: 100, align: 'right' as const },
  { key: 'adjustedConverted', label: '조정환산액', width: 90, align: 'right' as const },
  { key: 'paymentMethod', label: '납입방법', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'expiryDate', label: '만기일자', width: 90 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractor', label: '계약자', width: 80 },
  { key: 'division', label: '사업단', width: 80 },
  { key: 'headquarters', label: '본부', width: 80 },
  { key: 'branch', label: '지점', width: 80 },
  { key: 'center', label: '센터', width: 80 },
  { key: 'team', label: '팀', width: 80 },
];

const detailSumFields = [
  'monthlyPremium', 'paidPremium', 'convertedPremium', 'adjustedConverted',
];

export default function DailyReport() {
  const [upperData, setUpperData] = useState<any[]>([]);
  const [upperTotalCount, setUpperTotalCount] = useState(0);
  const [detailData, setDetailData] = useState<any[]>([]);
  const [detailTotalCount, setDetailTotalCount] = useState(0);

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
    if (insurerType === '손���') return [{ label: '-전체-', value: '' }, ...NON_LIFE_INSURANCE_OPTIONS];
    return ALL_INSURANCE_OPTIONS;
  }, [insurerType]);
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [includeSubOrg, setIncludeSubOrg] = useState(false);

  const buildParams = () => ({
    storeCode: getStoreCode(orgValues),
    org: orgValues.filter(Boolean).join(',') || undefined,
    contractDateFrom: startDate || undefined,
    contractDateTo: endDate || undefined,
    paymentMethod: paymentMonthly ? '월납' : undefined,
    orgLevel: orgLevel || undefined,
    contractType: contractType || undefined,
    insurerType: insurerType || undefined,
    insurerCode: insurerCode || undefined,
    employeeCode: employeeCode || undefined,
    employeeName: employeeName || undefined,
    includeSubOrg: includeSubOrg ? 'Y' : undefined,
    dataSource: 'bonsa' as const,
  });

  const extractList = (data: any): any[] => {
    if (Array.isArray(data)) return data;
    if (data?.content && Array.isArray(data.content)) return data.content;
    return [];
  };

  const fetchData = async () => {
    const params = buildParams();
    if (!params.contractDateFrom) return;

    try {
      const res = await statsApi.getDailyReportByOrg(params);
      const list = extractList(res.data);
      setUpperData(list);
      setUpperTotalCount(list.length);
    } catch (error) {
      console.error('Failed to fetch daily report:', error);
    }
  };

  // 하단 상세 그리드 합계 (footer)
  const detailFooter = useMemo(() => {
    if (detailData.length === 0) return undefined;
    const sums: Record<string, any> = {};
    detailSumFields.forEach((f) => { sums[f] = 0; });
    detailData.forEach((row) => {
      detailSumFields.forEach((f) => { sums[f] += (row[f] || 0); });
    });
    return sums;
  }, [detailData]);

  const handleRowClick = async (row: any) => {
    const params: any = {
      storeCode: getStoreCode(orgValues),
      contractDateFrom: startDate || undefined,
      contractDateTo: endDate || undefined,
      paymentMethod: paymentMonthly ? '월납' : undefined,
      contractType: contractType || undefined,
      insurerType: insurerType || undefined,
      insurerCode: insurerCode || undefined,
      includeSubOrg: includeSubOrg ? 'Y' : undefined,
    };
    // FC 행 클릭 시 해당 사원코드로 필터
    if (row.employeeCode) {
      params.employeeCode = row.employeeCode;
    }
    try {
      const res = await statsApi.getDailyReportDetail(params);
      const list = extractList(res.data);
      setDetailData(list);
      setDetailTotalCount(list.length);
    } catch (error) {
      console.error('Failed to fetch daily report detail:', error);
    }
  };

  const handleSearch = () => {
    setDetailData([]);
    setDetailTotalCount(0);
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
          <RadioFilter label="보험��" name="insurerType" value={insurerType} onChange={(v) => { setInsurerType(v); setInsurerCode(''); }} options={INSURER_TYPE_OPTIONS} />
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
        totalCount={upperTotalCount}
        onRowClick={(row) => handleRowClick(row)}
      />
      <DataTable
        columns={detailColumns}
        data={detailData}
        footerData={detailFooter}
        title="영업일보 상세"
        totalCount={detailTotalCount}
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
