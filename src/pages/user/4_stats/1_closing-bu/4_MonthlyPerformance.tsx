
import { useState, useMemo } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter, DateRangeFilter, SelectFilter, TextFilter,
  RadioFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import {
  ALL_INSURANCE_OPTIONS, LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS,
  CONTRACT_STATUS_OPTIONS, PAYMENT_CYCLE_OPTIONS,
  INSURANCE_NAME_MAP,
} from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';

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

/** txt 기준 생보 보험사 표시 순서 (22개, 하나생명 없음) */
const LIFE_ISR_ORDER = [
  'ISR107', 'ISR106', 'ISR102', 'ISR103', 'ISR111', 'ISR108', 'ISR101',
  'ISR105', 'ISR112', 'ISR109', 'ISR104', 'ISR114', 'ISR110', 'ISR116',
  'ISR113', 'ISR122', 'ISR119', 'ISR118', 'ISR121', 'ISR120', 'ISR124', 'ISR117',
];

/** 손보 보험사 표시 순서 */
const NON_LIFE_ISR_ORDER = [
  'ISR201', 'ISR202', 'ISR203', 'ISR204', 'ISR205', 'ISR206', 'ISR207',
  'ISR208', 'ISR209', 'ISR210', 'ISR211', 'ISR212', 'ISR213',
];

const ISR_DISPLAY_ORDER = [...LIFE_ISR_ORDER, ...NON_LIFE_ISR_ORDER];

export default function MonthlyPerformance() {
  const [flatData, setFlatData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // Filter states
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const _now = new Date();
  const [startDate, setStartDate] = useState(`${_now.getFullYear()}-${String(_now.getMonth() + 1).padStart(2, '0')}-01`);
  const [endDate, setEndDate] = useState(() => { const d = new Date(_now.getFullYear(), _now.getMonth() + 1, 0); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; });
  const [productType, setProductType] = useState('');
  const [contractStatus, setContractStatus] = useState('');
  const [paymentMethod, setPaymentMethod] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const insurerCompanyOptions = useMemo(() => {
    if (insurerType === '생보') return [{ label: '-전체-', value: '' }, ...LIFE_INSURANCE_OPTIONS];
    if (insurerType === '손보') return [{ label: '-전체-', value: '' }, ...NON_LIFE_INSURANCE_OPTIONS];
    return ALL_INSURANCE_OPTIONS;
  }, [insurerType]);
  const [employeeCode, setEmployeeCode] = useState('');

  // 보험사 필터에 따라 고정 보험사 컬럼 결정
  const isrColumns = useMemo(() => {
    let codes: string[];
    if (insurerType === '생보') codes = LIFE_ISR_ORDER;
    else if (insurerType === '손보') codes = NON_LIFE_ISR_ORDER;
    else codes = ISR_DISPLAY_ORDER;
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
  }, [insurerType]);

  const columns = useMemo(() => {
    const baseColumns = [
      { key: 'label', label: '구분', width: 90 },
      {
        key: 'totalGroup', label: '합계',
        children: [
          { key: 'totalCount', label: '건수', width: 50, align: 'right' as const },
          { key: 'totalMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
          { key: 'totalFirstPremium', label: '월초보험료', width: 90, align: 'right' as const },
          { key: 'totalConverted', label: '환산1', width: 80, align: 'right' as const },
        ],
      },
    ];
    return [...baseColumns, ...isrColumns];
  }, [isrColumns]);

  const fetchData = async () => {
    try {
      const res = await statsApi.getMonthlyPerformanceAggregated({
        storeCode: getStoreCode(orgValues),
        contractDateFrom: startDate || undefined,
        contractDateTo: endDate || undefined,
        insurerCode: insurerCode || undefined,
        insurerType: insurerType || undefined,
        contractStatus: contractStatus || undefined,
        paymentMethod: paymentMethod || undefined,
        productType: productType || undefined,
        employeeCode: employeeCode || undefined,
        dataSource: 'saeobdan',
      });
      const aggregatedRows: any[] = Array.isArray(res.data) ? res.data : [];
      const rows = aggregatedRows.map((row) => {
        const flat: Record<string, any> = {
          performanceMonth: row.performanceMonth,
          label: row.label,
          totalCount: row.totalCount,
          totalFirstPremium: row.totalFirstPremium,
          totalMonthlyPremium: row.totalMonthlyPremium,
          totalConverted: row.totalConverted,
          lifeCount: row.lifeCount,
          lifeFirstPremium: row.lifeFirstPremium,
          lifeMonthlyPremium: row.lifeMonthlyPremium,
          lifeConverted: row.lifeConverted,
          nonLifeCount: row.nonLifeCount,
          nonLifeFirstPremium: row.nonLifeFirstPremium,
          nonLifeMonthlyPremium: row.nonLifeMonthlyPremium,
          nonLifeConverted: row.nonLifeConverted,
        };
        // Flatten insuranceData map into isr_${code}_* columns
        if (row.insuranceData) {
          for (const [code, data] of Object.entries(row.insuranceData)) {
            const d = data as any;
            flat[`isr_${code}_count`] = d.count || 0;
            flat[`isr_${code}_firstPremium`] = d.firstPremium || 0;
            flat[`isr_${code}_monthlyPremium`] = d.monthlyPremium || 0;
            flat[`isr_${code}_converted`] = d.converted || 0;
          }
        }
        return flat;
      });
      setFlatData(rows);
      setTotalCount(rows.length);
    } catch (error) {
      console.error('Failed to fetch monthly performance:', error);
    }
  };

  const handleSearch = () => {
    fetchData();
  };

  const handleCsvDownload = () => {
    const flatCols = flattenColumns(columns);
    exportToCsv(flatData, flatCols, '월별업적현황');
  };
  const handleExcelDownload = () => {
    const flatCols = flattenColumns(columns);
    exportToExcel(flatData, flatCols, '월별업적현황');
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
          <SelectFilter label="상품구분" value={productType} onChange={setProductType} options={PRODUCT_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="계약상태" value={contractStatus} onChange={setContractStatus} options={CONTRACT_STATUS_OPTIONS} />
          <SelectFilter label="납입방법" value={paymentMethod} onChange={setPaymentMethod} options={PAYMENT_CYCLE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="보험사" name="insurerType" value={insurerType} onChange={(v) => { setInsurerType(v); setInsurerCode(''); }} options={INSURER_TYPE_OPTIONS} />
          <SelectFilter label="" value={insurerCode} onChange={setInsurerCode} options={insurerCompanyOptions} width={140} disabled={insurerType === ''} />
          <TextFilter label="사번" value={employeeCode} onChange={setEmployeeCode} width={120} />
        </FilterRow>
      </FilterArea>

      <p className="warning-text">※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용</p>

      <DataTable columns={columns} data={flatData} title="월별업적현황" totalCount={totalCount} />
    </div>
  );
}
