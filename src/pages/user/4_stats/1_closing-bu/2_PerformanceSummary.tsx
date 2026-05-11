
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

const columns = [
  { key: 'businessUnit', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 70 },
  { key: 'employeeName', label: '사원', width: 80 },
  {
    key: 'headCount', label: '재적 및 가동',
    children: [
      { key: 'headCountTotal', label: '인원', width: 60, align: 'right' as const },
      { key: 'headCountActive', label: '가동', width: 60, align: 'right' as const },
      { key: 'activeRate', label: '가동율', width: 60, align: 'right' as const },
    ],
  },
  {
    key: 'life', label: '생보계',
    children: [
      { key: 'lifeCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'lifeMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
      { key: 'lifeFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'lifeMonthlyInsurance', label: '월납보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'lifeDetail', label: '생명보험',
    children: [
      { key: 'lifeWholeLife', label: '종신', width: 70, align: 'right' as const },
      { key: 'lifeProtection', label: '보장', width: 70, align: 'right' as const },
      { key: 'lifeCi', label: 'CI', width: 70, align: 'right' as const },
      { key: 'lifeExecutive', label: '경영인정기', width: 80, align: 'right' as const },
      { key: 'lifeTerm', label: '정기', width: 70, align: 'right' as const },
      { key: 'lifeAnnuity', label: '연금', width: 70, align: 'right' as const },
      { key: 'lifeAnnuitySavings', label: '연금저축', width: 80, align: 'right' as const },
      { key: 'lifeVariableWholeLife', label: '변액종신', width: 80, align: 'right' as const },
      { key: 'lifeVul', label: 'VUL', width: 70, align: 'right' as const },
      { key: 'lifeVa', label: 'VA', width: 70, align: 'right' as const },
    ],
  },
  {
    key: 'nonLife', label: '손보 장기계',
    children: [
      { key: 'nonLifeCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'nonLifeMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
      { key: 'nonLifeFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'nonLifeMonthlyInsurance', label: '월납보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'nonLifeDetail', label: '손해보험',
    children: [
      { key: 'nonLifeProtection', label: '보장', width: 70, align: 'right' as const },
      { key: 'nonLifeAnnuity', label: '연금', width: 70, align: 'right' as const },
      { key: 'nonLifeProperty', label: '재물', width: 70, align: 'right' as const },
      { key: 'nonLifeSavings', label: '저축', width: 70, align: 'right' as const },
    ],
  },
  {
    key: 'auto', label: '자동차',
    children: [
      { key: 'autoCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'autoPremium', label: '원수보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'general', label: '일반',
    children: [
      { key: 'generalCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'generalPremium', label: '원수보험료', width: 90, align: 'right' as const },
    ],
  },
];

export default function PerformanceSummary() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // Filter states
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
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
      setTotalCount(list.length);
    } catch (error) {
      console.error('Failed to fetch performance summary:', error);
    }
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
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
          <RadioFilter label="보험사" name="insurerType" value={insurerType} onChange={setInsurerType} options={INSURER_TYPE_OPTIONS} />
          <SelectFilter label="" value={insurerCode} onChange={setInsurerCode} options={insurerCompanyOptions} width={140} />
          <TextFilter label="사번" value={employeeCode} onChange={setEmployeeCode} width={120} />
          <TextFilter label="사원명" value={employeeName} onChange={setEmployeeName} width={120} />
          <CheckboxFilter label="" checked={includeSubOrg} onChange={setIncludeSubOrg} text="조직명포함(엑셀다운용)" />
        </FilterRow>
      </FilterArea>

      <p className="warning-text">※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용</p>

      <DataTable columns={columns} data={data} title="업적총괄" totalCount={totalCount} />
    </div>
  );
}
