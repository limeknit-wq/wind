import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { SelectFilter, MonthFilter, DateRangeFilter, SearchInput } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';

const BU_OPTIONS = [
  { label: '메가라이프', value: '메가라이프' },
];

const ACCOUNT_FILTER_OPTIONS = [
  { label: '-전체-', value: '' },
];

const VOUCHER_FILTER_OPTIONS = [
  { label: '-전체-', value: '' },
];

const bankColumns = [
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'cashMonth', label: '시재년월', width: 70 },
  { key: 'bankbookCode', label: '통장코드', width: 70 },
  { key: 'accountSubject', label: '계정과목', width: 90 },
  { key: 'transactionDate', label: '거래일자', width: 130 },
  { key: 'withdrawalAmount', label: '출금액', width: 100, align: 'right' as const },
  { key: 'depositAmount', label: '입금액', width: 100, align: 'right' as const },
  { key: 'balance', label: '잔액', width: 100, align: 'right' as const },
  { key: 'requester', label: '의뢰인', width: 90 },
  { key: 'counterAccountNumber', label: '상대계좌번호', width: 120 },
  { key: 'counterBank', label: '상대은행', width: 80 },
  { key: 'transactionType', label: '거래구분', width: 80 },
  { key: 'content', label: '내용', width: 150 },
  { key: 'voucherSelect', label: '증빙(선택)', width: 80 },
  { key: 'vendorName', label: '거래처명', width: 120 },
  { key: 'fileAttachment', label: '파일첨부', width: 70 },
];

const uploadColumns = [
  { key: 'cashMonth', label: '시재년월', width: 80 },
  { key: 'businessUnitName', label: '사업단명', width: 120 },
  { key: 'uploadDate', label: '업로드일자', width: 100 },
  { key: 'uploadCount', label: '업로드건수', width: 90, align: 'right' as const },
];

export default function CashReport() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [businessUnit, setBusinessUnit] = useState('메가라이프');
  const [cashMonth, setCashMonth] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [accountNumber, setAccountNumber] = useState('');
  const [accountFilter, setAccountFilter] = useState('');
  const [voucherFilter, setVoucherFilter] = useState('');
  const [activeTab, setActiveTab] = useState<'bank' | 'upload'>('bank');

  const fetchData = () => {
    if (activeTab === 'bank') {
      accountingApi.getCashStatements({
        accyymm: cashMonth?.replace(/-/g, '') || undefined,
        startDate: startDate?.replace(/-/g, '') || undefined,
        endDate: endDate?.replace(/-/g, '') || undefined,
        accountNumber: accountNumber || undefined,
        accountSubject: accountFilter || undefined,
        voucherType: voucherFilter || undefined,
      }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? [];
        setData(items);
        setTotalCount(result.totalElements ?? items.length);
      });
    } else {
      accountingApi.getCashStatementUploadStats({
        accyymm: cashMonth?.replace(/-/g, '') || undefined,
      }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? [];
        setData(items);
        setTotalCount(result.totalElements ?? items.length);
      });
    }
  };

  const handleTabChange = (tab: 'bank' | 'upload') => {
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
          <MonthFilter label="시재년월" value={cashMonth} onChange={setCashMonth} />
          <DateRangeFilter label="구간조회(거래일자)" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('당일')}>당일</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전전월')}>전전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전체')}>전체</button>
        </FilterRow>
        <FilterRow>
          <SearchInput value={accountNumber} onChange={setAccountNumber} placeholder="계좌번호(통장코드)" />
          <SelectFilter label="계정과목(필터)" value={accountFilter} onChange={setAccountFilter} options={ACCOUNT_FILTER_OPTIONS} />
          <SelectFilter label="증빙(필터)" value={voucherFilter} onChange={setVoucherFilter} options={VOUCHER_FILTER_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <div className="sub-tabs">
        <button className={`sub-tab ${activeTab === 'bank' ? 'active' : ''}`} onClick={() => handleTabChange('bank')}>통장시재표</button>
        <button className={`sub-tab ${activeTab === 'upload' ? 'active' : ''}`} onClick={() => handleTabChange('upload')}>업로드통계</button>
      </div>

      <DataTable
        columns={activeTab === 'bank' ? bankColumns : uploadColumns}
        data={data}
        title={activeTab === 'bank' ? '결과조회' : '사업단별, 시재자료 업로드 통계입니다'}
        totalCount={totalCount}
      />
    </div>
  );
}
