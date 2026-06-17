import { useState, useMemo } from 'react';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, MonthFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';
import { useBuOptions } from '../../../../store/storeStore';
import { MEGALIFE_ONLY, MEGALIFE_ORG_CODE } from '../../../../store/orgStore';

const INVOICE_TYPE_FILTER = [
  { label: '-전체-', value: '' },
];

const invoiceColumns = [
  { key: 'confirmedMonth', label: '확정년월', width: 65 },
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
  { key: 'confirmedMonth', label: '확정년월', width: 80 },
  { key: 'fileAttachment', label: '파일첨부', width: 120 },
  { key: 'remarks', label: '비고', width: 300 },
];

export default function TaxInvoice() {
  const buOptions = useBuOptions();
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [businessUnit, setBusinessUnit] = useState(MEGALIFE_ONLY ? MEGALIFE_ORG_CODE : '');
  const [confirmedMonth, setConfirmedMonth] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [invoiceTypeFilter, setInvoiceTypeFilter] = useState('');
  const [activeTab, setActiveTab] = useState<'hq' | 'bu' | 'paper'>('hq');

  const fetchData = () => {
    const params = {
      confirmedMonth: confirmedMonth?.replace(/-/g, '') || undefined,
      storeCode: businessUnit || undefined,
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

  const footerData = useMemo(() => {
    if (data.length === 0 || activeTab === 'paper') return undefined;
    return {
      category: '합계',
      totalAmount: data.reduce((sum, row) => sum + (Number(row.totalAmount) || 0), 0),
      supplyPrice: data.reduce((sum, row) => sum + (Number(row.supplyPrice) || 0), 0),
      taxAmount: data.reduce((sum, row) => sum + (Number(row.taxAmount) || 0), 0),
    };
  }, [data, activeTab]);

  const handleTabChange = (tab: 'hq' | 'bu' | 'paper') => {
    setActiveTab(tab);
    setData([]);
    setTotalCount(0);
  };

  return (
    <div className="page-content">
      <div className="filter-area-wrap">
        <div className="filter-area" style={{ display: 'flex', gap: 0 }}>
          {/* 왼쪽 박스: 사업단 + 확정년월 + 결과조회 */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 6, paddingRight: 20, borderRight: '1px solid var(--border-color, #ddd)' }}>
            <div className="filter-row">
              <SelectFilter label="사업단" value={businessUnit} onChange={setBusinessUnit} options={buOptions} disabled={MEGALIFE_ONLY} />
            </div>
            <div className="filter-row">
              <MonthFilter label="확정년월(업로드시,기준)" value={confirmedMonth} onChange={setConfirmedMonth} />
              <button type="button" className="btn btn-primary" onClick={fetchData}>결과조회</button>
            </div>
          </div>
          {/* 오른쪽 박스: 구간검색 + 계산서구분 + 검색 */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 6, paddingLeft: 20, flex: 1 }}>
            <div className="filter-row">
              <DateRangeFilter label="구간검색" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} quickButtons={['당일', '당월', '전월', '전전월', '전체']} />
            </div>
            <div className="filter-row">
              <SelectFilter label="계산서구분(필터)" value={invoiceTypeFilter} onChange={setInvoiceTypeFilter} options={INVOICE_TYPE_FILTER} />
              <button type="button" className="btn btn-primary" onClick={fetchData}>검색</button>
            </div>
          </div>
        </div>
      </div>

      <div className="sub-tabs">
        <button className={`sub-tab ${activeTab === 'hq' ? 'active' : ''}`} onClick={() => handleTabChange('hq')}>본사 업로드</button>
        <button className={`sub-tab ${activeTab === 'bu' ? 'active' : ''}`} onClick={() => handleTabChange('bu')}>사업단 업로드</button>
        <button className={`sub-tab ${activeTab === 'paper' ? 'active' : ''}`} onClick={() => handleTabChange('paper')}>종이계산서(파일첨부)</button>
      </div>

      <BasicTable
        columns={activeTab === 'paper' ? paperColumns : invoiceColumns}
        data={data}
        footerData={footerData}
        totalCount={totalCount}
      />
    </div>
  );
}
