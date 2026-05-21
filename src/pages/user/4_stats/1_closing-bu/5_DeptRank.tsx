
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
import type { ContractMaster } from '../../../../types';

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

/* ── 월납화보험료 계산 (일시납 = 0 제외) ── */
const PAYMENT_DIVISOR: Record<string, number> = {
  '월납': 1, '2월납': 2, '3월납': 3, '6월납': 6, '연납': 12, '년납': 12,
};
function calcMonthlyPremium(c: ContractMaster): number {
  const premium = c.originalPremium || 0;
  const divisor = PAYMENT_DIVISOR[c.paymentCycle || ''];
  if (!divisor) return 0;
  return Math.round(premium / divisor);
}

/* ── 집계 행 타입 ── */
interface AggRow {
  rank: number;
  businessUnit: string; headquarters: string; branch: string; center: string; team: string;
  employeeCode: string; employeeName: string;
  // 생손보 장기업적
  totalCount: number; totalMonthlyPremium: number; totalFirstPremium: number; totalOrigPremium: number; totalConverted: number;
  // 생보업적
  lifeCount: number; lifeMonthlyPremium: number; lifeFirstPremium: number; lifeMonthlyInsurance: number; lifeConverted: number;
  lifeOrigPremium: number;
  // 손보(장기)업적
  nonLifeCount: number; nonLifeMonthlyPremium: number; nonLifeFirstPremium: number; nonLifeMonthlyInsurance: number; nonLifeConverted: number;
  nonLifeOrigPremium: number;
  // 자동차
  autoCount: number; autoMonthlyPremium: number; autoFirstPremium: number;
  // 일반
  generalCount: number; generalMonthlyPremium: number; generalFirstPremium: number;
}

function groupKey(c: ContractMaster, queryType: string): string {
  if (queryType === '사원') return c.recruitEmployeeCode || '';
  const bu = c.businessUnitName || '';
  const hq = c.headquartersName || '';
  const br = c.subBranchName || '';
  const ct = c.centerName || '';
  const tm = c.teamName || '';
  switch (queryType) {
    case '사업단': return bu;
    case '본부': return `${bu}|${hq}`;
    case '지점': return `${bu}|${hq}|${br}`;
    case '센터': return `${bu}|${hq}|${br}|${ct}`;
    case '팀': return `${bu}|${hq}|${br}|${ct}|${tm}`;
    default: return bu;
  }
}

function getSortValue(r: AggRow, rankingType: string): number {
  switch (rankingType) {
    case '총건수': return r.totalCount;
    case '생보건수': return r.lifeCount;
    case '손보건수': return r.nonLifeCount;
    case '총보험료': return r.totalOrigPremium;
    case '생보보험료': return r.lifeOrigPremium;
    case '손보보험료': return r.nonLifeOrigPremium;
    case '총월납화보험료': return r.totalMonthlyPremium;
    case '생보월납화보험료': return r.lifeMonthlyPremium;
    case '손보월납화보험료': return r.nonLifeMonthlyPremium;
    default: return r.totalCount;
  }
}

function aggregateContracts(contracts: ContractMaster[], queryType: string, rankingType: string): AggRow[] {
  const groups = new Map<string, { list: ContractMaster[]; first: ContractMaster }>();

  // 사업단 미배정 사원(본부 직속 등) 제외 — MegaNet 동일
  for (const c of contracts) {
    if (!c.businessUnitName) continue;
    const k = groupKey(c, queryType);
    if (!groups.has(k)) groups.set(k, { list: [], first: c });
    groups.get(k)!.list.push(c);
  }

  const rows: AggRow[] = [];
  for (const [, g] of groups) {
    const row: AggRow = {
      rank: 0,
      businessUnit: g.first.businessUnitName || '', headquarters: g.first.headquartersName || '',
      branch: g.first.subBranchName || '', center: g.first.centerName || '', team: g.first.teamName || '',
      employeeCode: '', employeeName: '',
      totalCount: 0, totalMonthlyPremium: 0, totalFirstPremium: 0, totalOrigPremium: 0, totalConverted: 0,
      lifeCount: 0, lifeMonthlyPremium: 0, lifeFirstPremium: 0, lifeMonthlyInsurance: 0, lifeConverted: 0, lifeOrigPremium: 0,
      nonLifeCount: 0, nonLifeMonthlyPremium: 0, nonLifeFirstPremium: 0, nonLifeMonthlyInsurance: 0, nonLifeConverted: 0, nonLifeOrigPremium: 0,
      autoCount: 0, autoMonthlyPremium: 0, autoFirstPremium: 0,
      generalCount: 0, generalMonthlyPremium: 0, generalFirstPremium: 0,
    };

    if (queryType === '사원') {
      row.employeeCode = g.first.recruitEmployeeCode || '';
      row.employeeName = g.first.recruitEmployeeName || '';
    }

    for (const c of g.list) {
      const isr = c.insuranceCompanyCode || '';
      const ct = c.contractType || '';
      const firstP = c.firstPremium || 0;
      const monthlyP = calcMonthlyPremium(c);
      const monthlyIns = c.monthlyPremium || 0;
      const origP = c.originalPremium || 0;
      const converted = c.totalConvertedPremium || 0;

      if (ct === '자동차') {
        row.autoCount++; row.autoMonthlyPremium += monthlyP; row.autoFirstPremium += firstP;
      } else if (ct === '일반') {
        row.generalCount++; row.generalMonthlyPremium += monthlyP; row.generalFirstPremium += firstP;
      } else if (isr.startsWith('ISR1')) {
        row.lifeCount++; row.lifeMonthlyPremium += monthlyP; row.lifeFirstPremium += firstP;
        row.lifeMonthlyInsurance += monthlyIns; row.lifeConverted += converted; row.lifeOrigPremium += origP;
      } else if (isr.startsWith('ISR2')) {
        row.nonLifeCount++; row.nonLifeMonthlyPremium += monthlyP; row.nonLifeFirstPremium += firstP;
        row.nonLifeMonthlyInsurance += monthlyIns; row.nonLifeConverted += converted; row.nonLifeOrigPremium += origP;
      }
    }

    // 생손보 장기업적 합계
    row.totalCount = row.lifeCount + row.nonLifeCount;
    row.totalMonthlyPremium = row.lifeMonthlyPremium + row.nonLifeMonthlyPremium;
    row.totalFirstPremium = row.lifeFirstPremium + row.nonLifeFirstPremium;
    row.totalOrigPremium = row.lifeOrigPremium + row.nonLifeOrigPremium;
    row.totalConverted = row.lifeConverted + row.nonLifeConverted;
    rows.push(row);
  }

  rows.sort((a, b) => getSortValue(b, rankingType) - getSortValue(a, rankingType));
  return rows.map((r, i) => ({ ...r, rank: i + 1 }));
}

/* ── 컬럼 정의 ── */
const columns = [
  { key: 'rank', label: '순위', width: 50, align: 'center' as const },
  { key: 'businessUnit', label: '사업단', width: 80 },
  { key: 'headquarters', label: '본부', width: 80 },
  { key: 'branch', label: '지점', width: 80 },
  { key: 'center', label: '센터(팀)', width: 80 },
  { key: 'team', label: '팀', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 80 },
  {
    key: 'totalGroup', label: '생손보 장기업적',
    children: [
      { key: 'totalCount', label: '건수', width: 50, align: 'right' as const },
      { key: 'totalMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
      { key: 'totalFirstPremium', label: '초회보험료', width: 90, align: 'right' as const },
      { key: 'totalOrigPremium', label: '보험료', width: 90, align: 'right' as const },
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
  const [data, setData] = useState<AggRow[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const _now = new Date();
  const [startDate, setStartDate] = useState(`${_now.getFullYear()}-${String(_now.getMonth() + 1).padStart(2, '0')}-01`);
  const [endDate, setEndDate] = useState(() => { const d = new Date(_now.getFullYear(), _now.getMonth() + 1, 0); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; });
  const [rankingType, setRankingType] = useState('총건수');
  const [queryType, setQueryType] = useState('사원');
  const [contractStatus, setContractStatus] = useState('');
  const [paymentMethod, setPaymentMethod] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const insurerCompanyOptions = useMemo(() => {
    if (insurerType === '생보') return [{ label: '-전체-', value: '' }, ...LIFE_INSURANCE_OPTIONS];
    if (insurerType === '손보') return [{ label: '-전체-', value: '' }, ...NON_LIFE_INSURANCE_OPTIONS];
    return ALL_INSURANCE_OPTIONS;
  }, [insurerType]);
  const [productType, setProductType] = useState('장기');

  const fetchData = async () => {
    try {
      const res = await statsApi.getDeptRankingContracts({
        storeCode: getStoreCode(orgValues),
        contractDateFrom: startDate || undefined,
        contractDateTo: endDate || undefined,
        insurerCode: insurerCode || undefined,
        insurerType: insurerType || undefined,
        contractStatus: contractStatus || undefined,
        paymentMethod: paymentMethod || undefined,
        productType: productType || undefined,
        dataSource: DATA_SOURCE,
      });
      const contracts: ContractMaster[] = Array.isArray(res.data) ? res.data : [];
      const aggregated = aggregateContracts(contracts, queryType, rankingType);
      setData(aggregated);
      setTotalCount(aggregated.length);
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
