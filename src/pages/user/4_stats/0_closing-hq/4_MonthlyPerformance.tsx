
import { useState, useMemo, useEffect, useRef } from 'react';
import { statsApi } from '../../../../api/4_stats';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import {
  OrgFilter, InsurerFilter, DateRangeFilter, SelectFilter,
  RadioFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import {
  CONTRACT_STATUS_OPTIONS, EMPLOYEE_STATUS_OPTIONS, PAYMENT_CYCLE_OPTIONS,
} from '../../../../constants/options';
import { exportToExcel, exportToCsv, flattenColumns } from '../../../../utils/exportUtils';

const PRODUCT_TYPE_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '장기', value: '장기' },
  { label: '일반', value: '일반' },
  { label: '자동차', value: '자동차' },
];

const INSURANCE_COMPANY_NAMES: Record<string, string> = {
  ISR101: '교보생명', ISR102: 'DB생명', ISR103: '동양생명', ISR104: '흥국생명',
  ISR105: 'KDB생명', ISR106: '미래에셋생명', ISR107: '한화생명', ISR108: '삼성생명',
  ISR109: 'AIA생명', ISR110: 'ABL생명', ISR111: '(구)신한생명', ISR112: '메트라이프',
  ISR113: 'iM라이프', ISR114: '라이나생명', ISR116: 'NH생명', ISR117: '푸본현대생명',
  ISR118: '신한라이프', ISR119: 'KB생명', ISR120: '처브라이프생명', ISR121: '푸르덴셜생명',
  ISR122: 'IBK연금', ISR124: '카디프생명', ISR126: '하나생명',
  ISR201: 'KB손보', ISR202: 'DB손보', ISR203: 'MG손보', ISR204: 'AIG손보',
  ISR205: '메리츠화재', ISR206: '한화손보', ISR207: '현대해상', ISR208: '흥국화재',
  ISR209: '롯데손보', ISR210: '삼성화재', ISR211: '하나손보', ISR212: '농협손보',
  ISR213: '라이나손보',
};

/** txt 기준 생보 보험사 표시 순서 (22개) */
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

/** 월납화보험료 계산 (일시납 제외) */
function calcMonthlyPremium(c: any): number {
  const premium = c.originalPremium || 0;
  const cycle = c.paymentCycle || '';
  let divisor: number;
  switch (cycle) {
    case '월납': divisor = 1; break;
    case '2월납': divisor = 2; break;
    case '3월납': case '3개월납': divisor = 3; break;
    case '6월납': case '6개월납': divisor = 6; break;
    case '연납': case '년납': divisor = 12; break;
    default: return 0;
  }
  return Math.round(premium / divisor);
}

/** raw contracts → 업적년월별 집계 flat rows */
function aggregateByMonth(contracts: any[]): any[] {
  const byMonth = new Map<string, any[]>();
  for (const c of contracts) {
    const cd = (c.contractDate || '').replace(/-/g, '');
    const month = cd.substring(0, 6);
    if (!month || month.length < 6) continue;
    if (!byMonth.has(month)) byMonth.set(month, []);
    byMonth.get(month)!.push(c);
  }

  const rows: any[] = [];
  for (const month of [...byMonth.keys()].sort()) {
    const mcs = byMonth.get(month)!;
    const row: any = { label: `${month.substring(0, 4)}-${month.substring(4, 6)}` };

    // 보험사별 집계
    const isrMap = new Map<string, { count: number; mp: number; fp: number; cv: number }>();
    for (const c of mcs) {
      const isr = c.insuranceCompanyCode || '';
      if (!isr) continue;
      if (!isrMap.has(isr)) isrMap.set(isr, { count: 0, mp: 0, fp: 0, cv: 0 });
      const m = isrMap.get(isr)!;
      m.count++;
      m.mp += calcMonthlyPremium(c);
      m.fp += (c.firstPremium || 0);
      m.cv += (c.convertedP1stYear || 0);
    }

    let totalCount = 0, totalMp = 0, totalFp = 0, totalCv = 0;
    for (const [isr, m] of isrMap) {
      row[`isr_${isr}_count`] = m.count;
      row[`isr_${isr}_monthlyPremium`] = m.mp;
      row[`isr_${isr}_firstPremium`] = m.fp;
      row[`isr_${isr}_converted`] = m.cv;
      totalCount += m.count; totalMp += m.mp; totalFp += m.fp; totalCv += m.cv;
    }
    row.totalCount = totalCount;
    row.totalMonthlyPremium = totalMp;
    row.totalFirstPremium = totalFp;
    row.totalConverted = totalCv;
    rows.push(row);
  }
  return rows;
}

export default function MonthlyPerformance() {
  const [rawData, setRawData] = useState<any[]>([]);
  const [flatData, setFlatData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // Filter states
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const _now = new Date();
  const [startDate, setStartDate] = useState(`${_now.getFullYear()}-${String(_now.getMonth() + 1).padStart(2, '0')}-01`);
  const [endDate, setEndDate] = useState(() => { const d = new Date(_now.getFullYear(), _now.getMonth() + 1, 0); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; });
  const [productType, setProductType] = useState('장기');
  const [contractStatus, setContractStatus] = useState('');
  const [employmentType, setEmploymentType] = useState('');
  const [paymentMethod, setPaymentMethod] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  // 보험사 필터에 따라 고정 보험사 컬럼 결정
  const isrColumns = useMemo(() => {
    let codes: string[];
    if (insurerType === '생보') codes = LIFE_ISR_ORDER;
    else if (insurerType === '손보') codes = NON_LIFE_ISR_ORDER;
    else codes = ISR_DISPLAY_ORDER;
    return codes.map((code) => ({
      key: `isr_${code}`,
      label: INSURANCE_COMPANY_NAMES[code] || code,
      children: [
        { key: `isr_${code}_count`, label: '건수', width: 45, align: 'right' as const },
        { key: `isr_${code}_monthlyPremium`, label: '월납화보험료', width: 80, align: 'right' as const },
        { key: `isr_${code}_firstPremium`, label: '월초보험료', width: 80, align: 'right' as const },
        { key: `isr_${code}_converted`, label: '환산1', width: 70, align: 'right' as const },
      ],
    }));
  }, [insurerType]);

  // Issue 5: 합계 라벨 — 보험사 라디오에 따라 변경
  const totalLabel = useMemo(() => {
    if (insurerType === '생보') return '생보합계';
    if (insurerType === '손보') return '손보합계';
    return '생손보합계';
  }, [insurerType]);

  const columns = useMemo(() => {
    const baseColumns = [
      { key: 'label', label: '구분', width: 90 },
      {
        key: 'totalGroup', label: totalLabel,
        children: [
          { key: 'totalCount', label: '건수', width: 50, align: 'right' as const },
          { key: 'totalMonthlyPremium', label: '월납화보험료', width: 90, align: 'right' as const },
          { key: 'totalFirstPremium', label: '월초보험료', width: 90, align: 'right' as const },
          { key: 'totalConverted', label: '환산1', width: 80, align: 'right' as const },
        ],
      },
    ];
    return [...baseColumns, ...isrColumns];
  }, [isrColumns, totalLabel]);

  const fetchData = async () => {
    try {
      const res = await statsApi.getMonthlyPerformanceContracts({
        storeCode: getStoreCode(orgValues),
        contractDateFrom: startDate || undefined,
        contractDateTo: endDate || undefined,
        insurerCode: insurerCode || undefined,
        insurerType: insurerType || undefined,
        productType: productType || undefined,
        contractStatus: contractStatus || undefined,
        paymentMethod: paymentMethod || undefined,
        employeeCode: employeeCode || undefined,
        employmentType: employmentType || undefined,
        dataSource: 'bonsa',
      });
      const contracts = Array.isArray(res.data) ? res.data : [];
      setRawData(contracts);
      const flat = aggregateByMonth(contracts);
      setFlatData(flat);
      setTotalCount(flat.length);
    } catch (error) {
      console.error('Failed to fetch monthly performance:', error);
    }
  };

  // Issue 1: 페이지 마운트 시 기본 필터로 자동 조회
  const initialLoad = useRef(false);
  useEffect(() => {
    if (!initialLoad.current) {
      initialLoad.current = true;
      fetchData();
    }
  }, []);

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
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
          <SelectFilter label="상품구분" value={productType} onChange={setProductType} options={PRODUCT_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="계약상태" value={contractStatus} onChange={setContractStatus} options={CONTRACT_STATUS_OPTIONS} />
          <SelectFilter label="재직구분" value={employmentType} onChange={setEmploymentType} options={EMPLOYEE_STATUS_OPTIONS} />
          <SelectFilter label="납입방법" value={paymentMethod} onChange={setPaymentMethod} options={PAYMENT_CYCLE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <InsurerFilter typeValue={insurerType} companyValue={insurerCode} onTypeChange={setInsurerType} onCompanyChange={setInsurerCode} />
          {/* Issue 2: MegaNet 스타일 사번 — [코드입력] [돋보기] [..] [이름표시] */}
          <span className="filter-label">사번</span>
          <input
            type="text"
            className="filter-input"
            style={{ width: 80 }}
            value={employeeCode}
            onChange={(e) => { setEmployeeCode(e.target.value); setEmployeeName(''); }}
            placeholder=""
          />
          <input
            type="text"
            className="filter-input"
            style={{ width: 80 }}
            value={employeeName}
            readOnly
            placeholder=""
          />
          <button type="button" className="filter-search-btn" onClick={() => setEmployeeDialogOpen(true)}>
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/></svg>
          </button>
          <button type="button" className="filter-search-btn" onClick={() => setEmployeeDialogOpen(true)} style={{ minWidth: 24 }}>
            ..
          </button>
        </FilterRow>
      </FilterArea>

      <p className="warning-text">※ 통계관리 메뉴 "월납화보험료" 일시납 합산제외 적용</p>

      <BasicTable columns={columns} data={flatData} title="월별업적현황" totalCount={totalCount} sortable />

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
