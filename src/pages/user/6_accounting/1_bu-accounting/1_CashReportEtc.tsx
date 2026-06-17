import { useState, useMemo } from 'react';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, MonthFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';
import { useBuOptions } from '../../../../store/storeStore';
import { MEGALIFE_ONLY, MEGALIFE_ORG_CODE } from '../../../../store/orgStore';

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
  const buOptions = useBuOptions();
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [businessUnit, setBusinessUnit] = useState(MEGALIFE_ONLY ? MEGALIFE_ORG_CODE : '');
  const [paymentMonth, setPaymentMonth] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [accountFilter, setAccountFilter] = useState('');
  const [activeTab, setActiveTab] = useState<'etc' | 'upload'>('etc');

  const fetchData = () => {
    if (activeTab === 'etc') {
      accountingApi.getCashStatementEtc({
        accyymm: paymentMonth?.replace(/-/g, '') || undefined,
        storeCode: businessUnit || undefined,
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

  const footerData = useMemo(() => {
    if (data.length === 0) return undefined;
    if (activeTab === 'etc') {
      return {
        accountSubject: '합계',
        usageAmount: data.reduce((sum, row) => sum + (Number(row.usageAmount) || 0), 0),
      };
    } else {
      return {
        businessUnitName: '합계',
        uploadCount: data.reduce((sum, row) => sum + (Number(row.uploadCount) || 0), 0),
      };
    }
  }, [data, activeTab]);

  const handleTabChange = (tab: 'etc' | 'upload') => {
    setActiveTab(tab);
    setData([]);
    setTotalCount(0);
  };

  return (
    <div className="page-content">
      <div className="filter-area-wrap">
        <div className="filter-area" style={{ display: 'flex', gap: 0 }}>
          {/* 왼쪽 박스: 사업단 + 결제년월 + 결과조회/업로드삭제 */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 6, paddingRight: 20, borderRight: '1px solid var(--border-color, #ddd)' }}>
            <div className="filter-row">
              <SelectFilter label="사업단" value={businessUnit} onChange={setBusinessUnit} options={buOptions} disabled={MEGALIFE_ONLY} />
            </div>
            <div className="filter-row">
              <MonthFilter label="결제년월" value={paymentMonth} onChange={setPaymentMonth} />
              <button type="button" className="btn btn-primary" onClick={fetchData}>결과조회</button>
              <button type="button" className="btn" onClick={() => { setData([]); setTotalCount(0); }}>업로드삭제</button>
            </div>
          </div>
          {/* 오른쪽 박스: 사용일자 + 계정과목 + 검색 */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 6, paddingLeft: 20, flex: 1 }}>
            <div className="filter-row">
              <DateRangeFilter label="구간조회(사용일자)" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} quickButtons={['당일', '당월', '전월', '전전월', '전체']} />
            </div>
            <div className="filter-row">
              <SelectFilter label="계정과목(필터)" value={accountFilter} onChange={setAccountFilter} options={ACCOUNT_FILTER_OPTIONS} />
              <button type="button" className="btn btn-primary" onClick={fetchData}>검색</button>
            </div>
          </div>
        </div>
      </div>

      <div className="sub-tabs">
        <button className={`sub-tab ${activeTab === 'etc' ? 'active' : ''}`} onClick={() => handleTabChange('etc')}>기타 시재표</button>
        <button className={`sub-tab ${activeTab === 'upload' ? 'active' : ''}`} onClick={() => handleTabChange('upload')}>업로드통계</button>
      </div>

      <BasicTable
        columns={activeTab === 'etc' ? etcColumns : uploadColumns}
        data={data}
        footerData={footerData}
        title={activeTab === 'etc' ? '결과조회' : '사업단별, 시재자료 업로드 통계입니다'}
        totalCount={totalCount}
      />
    </div>
  );
}
