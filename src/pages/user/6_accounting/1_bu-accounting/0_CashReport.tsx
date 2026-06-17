import { useState, useMemo } from 'react';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, MonthFilter, DateRangeFilter, TextFilter } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';
import { useBuOptions } from '../../../../store/storeStore';
import { MEGALIFE_ONLY, MEGALIFE_ORG_CODE } from '../../../../store/orgStore';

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
  const buOptions = useBuOptions();
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [businessUnit, setBusinessUnit] = useState(MEGALIFE_ONLY ? MEGALIFE_ORG_CODE : '');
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
        storeCode: businessUnit || undefined,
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

  const footerData = useMemo(() => {
    if (data.length === 0) return undefined;
    if (activeTab === 'bank') {
      return {
        accountSubject: '합계',
        withdrawalAmount: data.reduce((sum, row) => sum + (Number(row.withdrawalAmount) || 0), 0),
        depositAmount: data.reduce((sum, row) => sum + (Number(row.depositAmount) || 0), 0),
      };
    } else {
      return {
        businessUnitName: '합계',
        uploadCount: data.reduce((sum, row) => sum + (Number(row.uploadCount) || 0), 0),
      };
    }
  }, [data, activeTab]);

  const handleTabChange = (tab: 'bank' | 'upload') => {
    setActiveTab(tab);
    setData([]);
    setTotalCount(0);
  };

  return (
    <div className="page-content">
      <div className="filter-area-wrap">
        <div className="filter-area" style={{ display: 'flex', gap: 0 }}>
          {/* 왼쪽 박스: 사업단 + 시재년월 + 결과조회/업로드삭제 */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 6, paddingRight: 20, borderRight: '1px solid var(--border-color, #ddd)' }}>
            <div className="filter-row">
              <SelectFilter label="사업단" value={businessUnit} onChange={setBusinessUnit} options={buOptions} disabled={MEGALIFE_ONLY} />
            </div>
            <div className="filter-row">
              <MonthFilter label="시재년월" value={cashMonth} onChange={setCashMonth} />
              <button type="button" className="btn btn-primary" onClick={fetchData}>결과조회</button>
              <button type="button" className="btn" onClick={() => { setData([]); setTotalCount(0); }}>업로드삭제</button>
            </div>
          </div>
          {/* 오른쪽 박스: 구간조회 + 계좌번호 + 검색 */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 6, paddingLeft: 20, flex: 1 }}>
            <div className="filter-row">
              <DateRangeFilter label="구간조회(거래일자)" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} quickButtons={['당일', '당월', '전월', '전전월', '전체']} />
            </div>
            <div className="filter-row">
              <TextFilter label="계좌번호(통장코드)" value={accountNumber} onChange={setAccountNumber} />
              <button type="button" className="btn btn-primary" onClick={fetchData}>검색</button>
            </div>
          </div>
        </div>
      </div>

      <div style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '6px 12px' }}>
        <SelectFilter label="계정과목(필터)" value={accountFilter} onChange={setAccountFilter} options={ACCOUNT_FILTER_OPTIONS} />
        <SelectFilter label="증빙(필터)" value={voucherFilter} onChange={setVoucherFilter} options={VOUCHER_FILTER_OPTIONS} />
      </div>

      <div className="sub-tabs">
        <button className={`sub-tab ${activeTab === 'bank' ? 'active' : ''}`} onClick={() => handleTabChange('bank')}>통장시재표</button>
        <button className={`sub-tab ${activeTab === 'upload' ? 'active' : ''}`} onClick={() => handleTabChange('upload')}>업로드통계</button>
      </div>

      <BasicTable
        columns={activeTab === 'bank' ? bankColumns : uploadColumns}
        data={data}
        footerData={footerData}
        title={activeTab === 'bank' ? '결과조회' : '사업단별, 시재자료 업로드 통계입니다'}
        totalCount={totalCount}
      />
    </div>
  );
}
