import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { SelectFilter, MonthFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';

const BU_OPTIONS = [
  { label: '메가라이프', value: '메가라이프' },
];

const ACCOUNT_FILTER_OPTIONS = [
  { label: '-전체-', value: '' },
];

const etcColumns = [
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'paymentMonth', label: '결제년월', width: 70 },
  { key: 'usageDate', label: '사용일자', width: 90 },
  { key: 'accountSubject', label: '계정과목', width: 100 },
  { key: 'vendorName', label: '거래처명', width: 120 },
  { key: 'usageAmount', label: '사용금액', width: 100, align: 'right' as const },
  { key: 'summary', label: '적요', width: 200 },
  { key: 'cardNumber', label: '카드번호', width: 130 },
  { key: 'registerEmployeeCode', label: '등록사원코드', width: 90 },
];

const uploadColumns = [
  { key: 'paymentMonth', label: '결제년월', width: 80 },
  { key: 'businessUnitName', label: '사업단명', width: 120 },
  { key: 'uploadDate', label: '업로드일자', width: 100 },
  { key: 'uploadCount', label: '업로드건수', width: 90, align: 'right' as const },
];

export default function CashReportEtc() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [businessUnit, setBusinessUnit] = useState('메가라이프');
  const [paymentMonth, setPaymentMonth] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [accountFilter, setAccountFilter] = useState('');
  const [activeTab, setActiveTab] = useState<'etc' | 'upload'>('etc');

  const fetchData = () => {
    if (activeTab === 'etc') {
      accountingApi.getCashStatementEtc({
        accyymm: paymentMonth?.replace(/-/g, '') || undefined,
        startDate: startDate?.replace(/-/g, '') || undefined,
        endDate: endDate?.replace(/-/g, '') || undefined,
        accountSubject: accountFilter || undefined,
      }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? [];
        setData(items);
        setTotalCount(result.totalElements ?? items.length);
      });
    } else {
      accountingApi.getCashStatementEtcUploadStats({
        accyymm: paymentMonth?.replace(/-/g, '') || undefined,
      }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? [];
        setData(items);
        setTotalCount(result.totalElements ?? items.length);
      });
    }
  };

  const handleTabChange = (tab: 'etc' | 'upload') => {
    setActiveTab(tab);
    setData([]);
    setTotalCount(0);
  };

  const handleQuickDate = (type: string) => {
    const now = new Date();
    const fmt = (d: Date) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
    if (type === '당일') { setStartDate(fmt(now)); setEndDate(fmt(now)); }
    else if (type === '당월') { setStartDate(`${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-01`); setEndDate(fmt(now)); }
    else if (type === '전월') { const d = new Date(now.getFullYear(), now.getMonth() - 1, 1); setStartDate(fmt(d)); setEndDate(fmt(new Date(now.getFullYear(), now.getMonth(), 0))); }
    else if (type === '전전월') { const d = new Date(now.getFullYear(), now.getMonth() - 2, 1); setStartDate(fmt(d)); setEndDate(fmt(new Date(now.getFullYear(), now.getMonth() - 1, 0))); }
    else if (type === '전체') { setStartDate(''); setEndDate(''); }
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <SelectFilter label="사업단" value={businessUnit} onChange={setBusinessUnit} options={BU_OPTIONS} />
          <MonthFilter label="결제년월" value={paymentMonth} onChange={setPaymentMonth} />
          <DateRangeFilter label="사용일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('당일')}>당일</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전전월')}>전전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전체')}>전체</button>
        </FilterRow>
        {activeTab === 'etc' && (
          <FilterRow>
            <SelectFilter label="계정과목(필터)" value={accountFilter} onChange={setAccountFilter} options={ACCOUNT_FILTER_OPTIONS} />
          </FilterRow>
        )}
      </FilterArea>

      <div className="sub-tabs">
        <button className={`sub-tab ${activeTab === 'etc' ? 'active' : ''}`} onClick={() => handleTabChange('etc')}>기타 시재표</button>
        <button className={`sub-tab ${activeTab === 'upload' ? 'active' : ''}`} onClick={() => handleTabChange('upload')}>업로드통계</button>
      </div>

      <DataTable
        columns={activeTab === 'etc' ? etcColumns : uploadColumns}
        data={data}
        title={activeTab === 'etc' ? '결과조회' : '사업단별, 시재자료 업로드 통계입니다'}
        totalCount={totalCount}
      />
    </div>
  );
}
