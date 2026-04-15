import { useState, useEffect, useMemo } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import {
  OrgFilter,
  getStoreCode,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  MonthFilter,
} from '../../../components/shared/FilterField';
import { contractApi } from '../../../api/3_contract';
import {
  generateYearOptions,
  MONTH_OPTIONS,
  COMMISSION_RATE_TYPE_OPTIONS,
  CANCELLATION_TYPE_OPTIONS,
} from '../../../constants/options';

const SUB_TABS = ['신계약'] as const;

const columns = [
  { key: 'no', label: 'NO', width: 50 },
  { key: 'collectionAgentCode', label: '수금코드', width: 80 },
  { key: 'collectionEmployeeName', label: '사원명', width: 80 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 100 },
  { key: 'recruitEmployeeName', label: '모집사원명', width: 90 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'contractType', label: '생손보구분', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'insuredName', label: '피보험자', width: 80 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'monthlyPremium', label: '월납화보험료', width: 100 },
  { key: 'actualPremium', label: '보험료', width: 100 },
  { key: 'convertedP1stYear', label: '환산보험료', width: 100 },
  { key: 'totalConvertedPremium', label: '조정환산액', width: 100 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractDetailStatus', label: '계약상세', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'paymentCycle', label: '납입방법', width: 80 },
  { key: 'lastPaymentDate', label: '납입일', width: 100 },
  { key: 'lastPaymentMonth', label: '최종납입', width: 100 },
  { key: 'lastPaymentInstallment', label: '최종절도', width: 80 },
];

const SUM_FIELDS = ['monthlyPremium', 'actualPremium', 'convertedP1stYear', 'totalConvertedPremium'];

function getLastDayOfMonth(year: number, month: number): number {
  return new Date(year, month, 0).getDate();
}

export default function NewContractClosing() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);

  // Row 1: year / month
  const yearOptions = useMemo(() => generateYearOptions(6), []);
  const [selectedYear, setSelectedYear] = useState(String(new Date().getFullYear()));
  const [selectedMonth, setSelectedMonth] = useState('');

  // Row 2: 취급일
  const [handleStartDate, setHandleStartDate] = useState('');
  const [handleEndDate, setHandleEndDate] = useState('');

  // Row 3: 봉사료, 봉직기간
  const [commissionRateType, setCommissionRateType] = useState('all');
  const [commissionPeriod, setCommissionPeriod] = useState('');

  // Row 4: 해약구분, 해약기간
  const [cancellationType, setCancellationType] = useState('');
  const [cancelStartDate, setCancelStartDate] = useState('');
  const [cancelEndDate, setCancelEndDate] = useState('');

  // Row 5: 조직
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // Compute date range from year/month selectors
  const computedDateRange = useMemo(() => {
    const year = Number(selectedYear);
    if (selectedMonth) {
      const month = Number(selectedMonth);
      const from = `${year}-${selectedMonth}-01`;
      const to = `${year}-${selectedMonth}-${String(getLastDayOfMonth(year, month)).padStart(2, '0')}`;
      return { from, to };
    }
    return { from: `${year}-01-01`, to: `${year}-12-31` };
  }, [selectedYear, selectedMonth]);

  const fetchData = (page = 0) => {
    // 취급일 overrides year/month if both set
    const dateFrom = handleStartDate || computedDateRange.from;
    const dateTo = handleEndDate || computedDateRange.to;

    contractApi.getNewContractClosing({
      contractDateFrom: dateFrom || undefined,
      contractDateTo: dateTo || undefined,
      contractStatus: cancellationType || undefined,
      storeCode: getStoreCode(orgValues),
      page,
    }).then((res) => {
      setData((res.data?.content ?? []).map((item: any, idx: number) => ({ ...item, no: idx + 1 })));
      setTotalCount(res.data?.totalElements ?? 0);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData(0);
  };

  const computedFooter = useMemo(() => {
    const footer: Record<string, any> = { no: '합계' };
    columns.forEach((col) => {
      if (SUM_FIELDS.includes(col.key)) {
        footer[col.key] = data
          .reduce((sum, row) => sum + (Number(row[col.key]) || 0), 0)
          .toLocaleString();
      } else {
        footer[col.key] = '';
      }
    });
    return footer;
  }, [data]);

  // Computed display for selected date range
  const dateRangeDisplay = useMemo(() => {
    if (selectedMonth) {
      return `${selectedYear}년 ${selectedMonth}월`;
    }
    return `${selectedYear}년 전체`;
  }, [selectedYear, selectedMonth]);

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        showExcel
        showCsv
        extraButtons={
          <>
            <button type="button" className="btn btn-outline-primary">정산</button>
            <button type="button" className="btn btn-outline-primary">업로드</button>
            <button type="button" className="btn btn-outline-primary">현황</button>
            <button type="button" className="btn btn-outline-primary">관리현황</button>
            <button type="button" className="btn btn-outline-primary">정류</button>
          </>
        }
      >
        <FilterRow>
          <SelectFilter
            label="조회 해당년도"
            value={selectedYear}
            onChange={setSelectedYear}
            options={yearOptions}
          />
          <SelectFilter
            label="~전월"
            value={selectedMonth}
            onChange={setSelectedMonth}
            options={MONTH_OPTIONS}
          />
          <span className="filter-label">조회기간</span>
          <span className="info-text">{dateRangeDisplay}</span>
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="취급일"
            startDate={handleStartDate}
            endDate={handleEndDate}
            onStartDateChange={setHandleStartDate}
            onEndDateChange={setHandleEndDate}
            showQuickButtons
            quickButtons={['당월', '전월', '전전월', '전체']}
          />
        </FilterRow>
        <FilterRow>
          <RadioFilter
            label="봉사료"
            name="commissionRateType"
            value={commissionRateType}
            onChange={setCommissionRateType}
            options={COMMISSION_RATE_TYPE_OPTIONS}
          />
          <MonthFilter
            label="봉직기간"
            value={commissionPeriod}
            onChange={setCommissionPeriod}
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter
            label="해약구분"
            value={cancellationType}
            onChange={setCancellationType}
            options={CANCELLATION_TYPE_OPTIONS}
          />
          <DateRangeFilter
            label="해약기간"
            startDate={cancelStartDate}
            endDate={cancelEndDate}
            onStartDateChange={setCancelStartDate}
            onEndDateChange={setCancelEndDate}
            showQuickButtons={false}
          />
        </FilterRow>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
      </FilterArea>

      <div className="info-text">
        ※ '환납화보험료'란, 보험료 납입방법 (월납, 2개월납...) 보험료를 월단위로 환산한 보험료를 의미합니다.
      </div>
      <div className="info-text">
        ※ '정산마감(데이터)'란, 보험료 납입방법의 (월납, 2개월납, 사무보험은, 사무보험이) 보험료를 관리하기 위해 만들었습니다.
      </div>

      <div className="mt-3">
        <div className="sub-tabs">
          {SUB_TABS.map((tab) => (
            <button
              key={tab}
              type="button"
              className={`sub-tab${activeSubTab === tab ? ' active' : ''}`}
              onClick={() => setActiveSubTab(tab)}
            >
              {tab}
            </button>
          ))}
        </div>
      </div>

      <DataTable
        columns={columns}
        data={data}
        footerData={computedFooter}
        totalCount={totalCount}
        title="신계약 마감조회(전월)"
      />
    </div>
  );
}
