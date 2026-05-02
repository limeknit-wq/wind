import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { SelectFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../../constants/options';

const invoiceColumns = [
  { key: 'colUnnamed', label: '확정년월', width: 80 },
  { key: 'storeCode', label: '점포코드', width: 80 },
  { key: 'writeDate', label: '작성일자', width: 90 },
  { key: 'number', label: '승인번호', width: 120 },
  { key: 'issueDateValue', label: '발급일자', width: 90 },
  { key: 'dateValue', label: '전송일자', width: 90 },
  { key: 'supplierName', label: '공급자상호', width: 100 },
  { key: 'supplierRepresentative', label: '공급자대표', width: 80 },
  { key: 'buyerName', label: '공급받는자상호', width: 100 },
  { key: 'buyerRepresentative', label: '공급받는자대표', width: 80 },
  { key: 'totalAmount', label: '합계금액', width: 110, align: 'right' as const },
  { key: 'supplyPrice', label: '공급가액', width: 110, align: 'right' as const },
  { key: 'issueType', label: '발급유형', width: 80 },
  { key: 'category', label: '영수청구', width: 80 },
  { key: 'remarks', label: '비고', width: 120 },
];

const taxInvoiceColumns = [
  { key: 'colUnnamed', label: '확정년월', width: 80 },
  { key: 'storeCode', label: '점포코드', width: 80 },
  { key: 'category', label: '계산서구분', width: 80 },
  { key: 'writeDate', label: '작성일자', width: 90 },
  { key: 'number', label: '승인번호', width: 120 },
  { key: 'issueDateValue', label: '발급일자', width: 90 },
  { key: 'dateValue', label: '전송일자', width: 90 },
  { key: 'supplierName', label: '공급자상호', width: 100 },
  { key: 'buyerName', label: '공급받는자상호', width: 100 },
  { key: 'totalAmount', label: '합계금액', width: 110, align: 'right' as const },
  { key: 'supplyPrice', label: '공급가액', width: 110, align: 'right' as const },
  { key: 'taxAmount', label: '세액', width: 100, align: 'right' as const },
  { key: 'issueType', label: '발급유형', width: 80 },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function TaxInvoice() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [baseMonth, setBaseMonth] = useState('2022-01');
  const [activeTab, setActiveTab] = useState<'invoice' | 'taxInvoice'>('invoice');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    if (!baseMonth) return;
    if (activeTab === 'invoice') {
      accountingApi.getDeclarationGSS({
        confirmedMonth: baseMonth,
      }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? [];
        setData(items);
        setTotalCount(items.length);
      });
    } else {
      accountingApi.getDeclarationTaxGSS({
        confirmedMonth: baseMonth,
      }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? [];
        setData(items);
        setTotalCount(items.length);
      });
    }
  };

  const handleSearch = () => {
    fetchData();
  };

  const handleTabChange = (tab: 'invoice' | 'taxInvoice') => {
    setActiveTab(tab);
    setData([]);
    setTotalCount(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <SelectFilter label="확정년월" value={baseMonth} onChange={setBaseMonth} options={yearMonthOptions} />
          <DateRangeFilter label="기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>

      <div className="sub-tabs">
        <button className={`sub-tab ${activeTab === 'invoice' ? 'active' : ''}`} onClick={() => handleTabChange('invoice')}>발행의뢰서</button>
        <button className={`sub-tab ${activeTab === 'taxInvoice' ? 'active' : ''}`} onClick={() => handleTabChange('taxInvoice')}>세금계산서</button>
      </div>

      <DataTable
        columns={activeTab === 'invoice' ? invoiceColumns : taxInvoiceColumns}
        data={data}
        title={activeTab === 'invoice' ? '발행의뢰서' : '세금계산서'}
        totalCount={totalCount}
      />
    </div>
  );
}
