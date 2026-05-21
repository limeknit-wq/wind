
import { useState, useMemo } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter, DateRangeFilter, SelectFilter, RadioFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import {
  ALL_INSURANCE_OPTIONS, LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS,
} from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';

const DATA_SOURCE = 'saeobdan';

const RANKING_TYPE_OPTIONS = [
  { label: '총건수', value: '총건수' },
  { label: '생보건수', value: '생보건수' },
  { label: '손보건수', value: '손보건수' },
  { label: '총보험료', value: '총보험료' },
  { label: '생보보험료', value: '생보보험료' },
  { label: '손보보험료', value: '손보보험료' },
  { label: '총월납화보험료', value: '총월납화보험료' },
  { label: '생보월납화보험료', value: '생보월납화보험료' },
  { label: '손보월납화보험료', value: '손보월납화보험료' },
];

const QUERY_TYPE_OPTIONS = [
  { label: '사업단', value: '사업단' },
  { label: '본부', value: '본부' },
  { label: '지점', value: '지점' },
  { label: '센터(팀)', value: '센터' },
  { label: '팀', value: '팀' },
  { label: '사원', value: '사원' },
];

const CONTRACT_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '정상', value: '정상' },
  { label: '청약철회', value: '청약철회' },
  { label: '반송', value: '반송' },
  { label: '해지', value: '해지' },
  { label: '실효', value: '실효' },
  { label: '해약', value: '해약' },
  { label: '소멸', value: '소멸' },
  { label: '휴면', value: '휴면' },
  { label: '민원해지', value: '민원해지' },
  { label: '품보해지', value: '품보해지' },
  { label: '기타', value: '기타' },
];

const PAYMENT_METHOD_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '월납', value: '월납' },
  { label: '3개월납', value: '3월납' },
  { label: '6개월납', value: '6월납' },
  { label: '년납', value: '연납' },
  { label: '일시납', value: '일시납' },
];

const PRODUCT_TYPE_OPTIONS = [
  { label: '장기', value: '장기' },
  { label: '일반', value: '일반' },
  { label: '자동차', value: '자동차' },
];

const INSURER_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '생보', value: '생보' },
  { label: '손보', value: '손보' },
];

/* ── 순위 정렬 (서버 데이터를 순위구분 변경 시 클라이언트에서 재정렬) ── */
function getSortValue(r: any, rankingType: string): number {
  switch (rankingType) {
    case '총건수': return r.totalCount || 0;
    case '생보건수': return r.lifeCount || 0;
    case '손보건수': return r.nonLifeCount || 0;
    case '총보험료': return r.totalPremium || 0;
    case '생보보험료': return r.lifeFirstPremium || 0;
    case '손보보험료': return r.nonLifeFirstPremium || 0;
    case '총월납화보험료': return r.totalMonthlyPremium || 0;
    case '생보월납화보험료': return r.lifeMonthlyPremium || 0;
    case '손보월납화보험료': return r.nonLifeMonthlyPremium || 0;
    default: return r.totalCount || 0;
  }
}

/* ── 컬럼 정의 ── */
const columns = [
  { key: 'rank', label: '순위', width: 50, align: 'center' as const },
  { key: 'businessUnit', label: '사업단', width: 80 },
  { key: 'headquarters', label: '본부', width: 80 },
  { key: 'branch', label: '지점', width: 80 },
  { key: 'center', label: '센터(팀)', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 80 },
  {
    key: 'totalGroup', label: '생손보 장기업적',
    children: [
      { key: 'totalCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'totalMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
      { key: 'totalFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'totalPremium', label: '보험료', width: 90, align: 'right' as const },
      { key: 'totalConverted', label: '환산', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'life', label: '생보업적',
    children: [
      { key: 'lifeCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'lifeMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
      { key: 'lifeFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'lifeMonthlyInsurance', label: '월납보험료', width: 90, align: 'right' as const },
      { key: 'lifeConverted', label: '환산', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'nonLife', label: '손보(장기)업적',
    children: [
      { key: 'nonLifeCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'nonLifeMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
      { key: 'nonLifeFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'nonLifeMonthlyInsurance', label: '월납보험료', width: 90, align: 'right' as const },
      { key: 'nonLifeConverted', label: '환산', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'auto', label: '자동차',
    children: [
      { key: 'autoCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'autoMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
      { key: 'autoFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: 'general', label: '일반',
    children: [
      { key: 'generalCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'generalMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
      { key: 'generalFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
    ],
  },
];

export default function DeptRank() {
  const [serverData, setServerData] = useState<any[]>([]);

  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const _now = new Date();
  const [startDate, setStartDate] = useState(`${_now.getFullYear()}-${String(_now.getMonth() + 1).padStart(2, '0')}-01`);
  const [endDate, setEndDate] = useState(() => { const d = new Date(_now.getFullYear(), _now.getMonth() + 1, 0); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; });
  const [rankingType, setRankingType] = useState('총건수');
  const [queryType, setQueryType] = useState('사원');
  const [contractStatus, setContractStatus] = useState('C01');
  const [paymentMethod, setPaymentMethod] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const insurerCompanyOptions = useMemo(() => {
    if (insurerType === '생보') return [{ label: '-전체-', value: '' }, ...LIFE_INSURANCE_OPTIONS];
    if (insurerType === '손보') return [{ label: '-전체-', value: '' }, ...NON_LIFE_INSURANCE_OPTIONS];
    return ALL_INSURANCE_OPTIONS;
  }, [insurerType]);
  const [productType, setProductType] = useState('장기');

  // rankingType 변경 시 클라이언트에서 재정렬 (서버 재호출 불필요)
  const data = useMemo(() => {
    if (!serverData.length) return [];
    const sorted = [...serverData].sort((a, b) => getSortValue(b, rankingType) - getSortValue(a, rankingType));
    return sorted.map((r, i) => ({ ...r, rank: i + 1 }));
  }, [serverData, rankingType]);
  const totalCount = data.length;

  const fetchData = async () => {
    try {
      const res = await statsApi.getDeptRankingAggregated({
        storeCode: getStoreCode(orgValues),
        contractDateFrom: startDate || undefined,
        contractDateTo: endDate || undefined,
        insurerCode: insurerCode || undefined,
        insurerType: insurerType || undefined,
        contractStatus: contractStatus || undefined,
        paymentMethod: paymentMethod || undefined,
        productType: productType || undefined,
        queryType: queryType || undefined,
        rankingType: rankingType || undefined,
        dataSource: DATA_SOURCE,
      });
      setServerData(Array.isArray(res.data) ? res.data : []);
    } catch (error) {
      console.error('Failed to fetch dept ranking:', error);
    }
  };

  const handleSearch = () => { fetchData(); };
  const handleCsvDownload = () => { exportToCsv(data, flattenColumns(columns), '부문별업적순위'); };
  const handleExcelDownload = () => { exportToExcel(data, flattenColumns(columns), '부문별업적순위'); };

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
          <SelectFilter label="순위구분" value={rankingType} onChange={setRankingType} options={RANKING_TYPE_OPTIONS} />
          <SelectFilter label="조회구분" value={queryType} onChange={setQueryType} options={QUERY_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="계약상태" value={contractStatus} onChange={setContractStatus} options={CONTRACT_STATUS_OPTIONS} />
          <SelectFilter label="납입방법" value={paymentMethod} onChange={setPaymentMethod} options={PAYMENT_METHOD_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="보험사" name="insurerType" value={insurerType} onChange={(v) => { setInsurerType(v); setInsurerCode(''); }} options={INSURER_TYPE_OPTIONS} />
          <SelectFilter label="" value={insurerCode} onChange={setInsurerCode} options={insurerCompanyOptions} width={140} disabled={insurerType === ''} />
          <SelectFilter label="상품구분" value={productType} onChange={setProductType} options={PRODUCT_TYPE_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <p className="warning-text">※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용</p>

      <DataTable columns={columns} data={data} title="부문별업적순위" totalCount={totalCount} scrollable />
    </div>
  );
}
