import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { MonthFilter, DateRangeFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';

const INVOICE_TYPE_FILTER = [
  { label: '-선택-', value: '' },
];

const invoiceColumns = [
  { key: 'colUnnamed', label: '확정년월', width: 65 },
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'category', label: '계산서구분', width: 60 },
  { key: 'writeDate', label: '작성일자', width: 75 },
  { key: 'number', label: '승인번호', width: 180 },
  { key: 'issueDateValue', label: '발급일자', width: 75 },
  { key: 'dateValue', label: '전송일자', width: 75 },
  { key: 'businessRegistrationNumber', label: '공급자사업자등록번호', width: 120 },
  { key: 'businessNumber', label: '공급자.종사업장번호', width: 100 },
  { key: 'supplierName', label: '공급자.상호', width: 120 },
  { key: 'supplierRepresentative', label: '공급자.대표자명', width: 80 },
  { key: 'supplierAddress', label: '공급자.주소', width: 200 },
  { key: 'buyerBusinessRegistrationNumber', label: '공급받는자사업자등록번호', width: 130 },
  { key: 'buyerBusinessNumber', label: '공급받는자.종사업장번호', width: 110 },
  { key: 'buyerName', label: '공급받는자.상호', width: 120 },
  { key: 'buyerRepresentative', label: '공급받는자.대표자명', width: 90 },
  { key: 'buyerAddress', label: '공급받는자.주소', width: 200 },
  { key: 'totalAmount', label: '합계금액', width: 100, align: 'right' as const },
  { key: 'supplyPrice', label: '공급가액', width: 100, align: 'right' as const },
  { key: 'taxAmount', label: '세액', width: 90, align: 'right' as const },
  { key: 'taxClassification', label: '전자세금계산서분류', width: 100 },
  { key: 'taxKind', label: '전자세금계산서종류', width: 100 },
  { key: 'issueType', label: '발급유형', width: 70 },
  { key: 'remarks', label: '비고', width: 100 },
  { key: 'category2', label: '영수청구구분', width: 80 },
  { key: 'email', label: '공급자.이메일', width: 130 },
  { key: 'email1', label: '공급받는자.이메일1', width: 130 },
  { key: 'email2', label: '공급받는자.이메일2', width: 130 },
  { key: 'itemDate', label: '품목일자', width: 75 },
  { key: 'itemName', label: '품목명', width: 120 },
  { key: 'itemSpec', label: '품목규격', width: 80 },
  { key: 'itemQuantity', label: '품목수량', width: 70, align: 'right' as const },
  { key: 'itemUnitPrice', label: '품목단가', width: 90, align: 'right' as const },
  { key: 'itemSupplyPrice', label: '품목공급가액', width: 100, align: 'right' as const },
  { key: 'itemTaxAmount', label: '품목세액', width: 90, align: 'right' as const },
  { key: 'itemRemarks', label: '품목비고', width: 100 },
];

const paperColumns = [
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'colUnnamed', label: '확정년월', width: 80 },
  { key: 'fileAttachment', label: '파일첨부', width: 120 },
  { key: 'remarks', label: '비고', width: 300 },
];

export default function TaxInvoice() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [confirmedMonth, setConfirmedMonth] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [invoiceTypeFilter, setInvoiceTypeFilter] = useState('');
  const [activeTab, setActiveTab] = useState<'hq' | 'bu' | 'paper'>('hq');

  const fetchData = () => {
    // 탭별 storeCode: 본사=0000000000, 사업단=0000000010
    const tabStoreCode = activeTab === 'hq' ? '0000000000' : activeTab === 'bu' ? '0000000010' : undefined;
    const params = {
      confirmedMonth: confirmedMonth?.replace(/-/g, '') || undefined,
      storeCode: tabStoreCode,
      startDate: startDate?.replace(/-/g, '') || undefined,
      endDate: endDate?.replace(/-/g, '') || undefined,
      invoiceType: invoiceTypeFilter || undefined,
    };
    if (activeTab === 'hq') {
      accountingApi.getTaxInvoiceHq(params).then((res) => {
        const result = res.data as any;
        const items = result.content ?? [];
        setData(items);
        setTotalCount(result.totalElements ?? items.length);
      });
    } else if (activeTab === 'bu') {
      accountingApi.getTaxInvoiceBu(params).then((res) => {
        const result = res.data as any;
        const items = result.content ?? [];
        setData(items);
        setTotalCount(result.totalElements ?? items.length);
      });
    } else {
      accountingApi.getTaxInvoicePaper(params).then((res) => {
        const result = res.data as any;
        const items = result.content ?? [];
        setData(items);
        setTotalCount(result.totalElements ?? items.length);
      });
    }
  };

  const handleTabChange = (tab: 'hq' | 'bu' | 'paper') => {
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
          <MonthFilter label="확정년월(업로드시,기준)" value={confirmedMonth} onChange={setConfirmedMonth} />
          <DateRangeFilter label="구간검색" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('당일')}>당일</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전전월')}>전전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleQuickDate('전체')}>전체</button>
        </FilterRow>
        {activeTab === 'bu' && (
          <FilterRow>
            <SelectFilter label="계산서구분(필터)" value={invoiceTypeFilter} onChange={setInvoiceTypeFilter} options={INVOICE_TYPE_FILTER} />
          </FilterRow>
        )}
      </FilterArea>

      <div className="sub-tabs">
        <button className={`sub-tab ${activeTab === 'hq' ? 'active' : ''}`} onClick={() => handleTabChange('hq')}>본사 업로드</button>
        <button className={`sub-tab ${activeTab === 'bu' ? 'active' : ''}`} onClick={() => handleTabChange('bu')}>사업단 업로드</button>
        <button className={`sub-tab ${activeTab === 'paper' ? 'active' : ''}`} onClick={() => handleTabChange('paper')}>종이계산서(파일첨부)</button>
      </div>

      <DataTable
        columns={activeTab === 'paper' ? paperColumns : invoiceColumns}
        data={data}
        totalCount={totalCount}
      />
    </div>
  );
}
