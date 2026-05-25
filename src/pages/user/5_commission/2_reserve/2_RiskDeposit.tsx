
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, MonthFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';

const summaryColumns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'employmentStatus', label: '재직구분', width: 60 },
  { key: 'branchName', label: '본부', width: 85 },
  { key: 'subBranchName', label: '지점', width: 85 },
  { key: 'centerName', label: '센터', width: 85 },
  { key: 'teamName', label: '팀', width: 70 },
  { key: 'cumulativeAccumulation', label: '누적적립액', width: 90, align: 'right' as const },
  { key: 'cumulativeInterest', label: '누적이자액', width: 90, align: 'right' as const },
];

const detailColumns = [
  { key: 'performanceMonth', label: '업적년월', width: 70 },
  { key: 'installment', label: '회차', width: 50, align: 'right' as const },
  { key: 'paymentType', label: '지급구분', width: 60 },
  { key: 'preTaxTotalPayment', label: '세전지급총액', width: 90, align: 'right' as const },
  { key: 'accumulationRate', label: '적립율', width: 55, align: 'right' as const },
  { key: 'currentMonthAccumulation', label: '당월적립액', width: 85, align: 'right' as const },
  { key: 'cumulativeAccumulation', label: '누적적립액', width: 90, align: 'right' as const },
  { key: 'interestAmount', label: '이자액', width: 70, align: 'right' as const },
  { key: 'cumulativeInterest', label: '누적이자액', width: 90, align: 'right' as const },
  { key: 'interestTax', label: '이자과세', width: 70, align: 'right' as const },
  { key: 'expectedAfterTaxAmount', label: '예상세후추령액', width: 100, align: 'right' as const },
  { key: 'paymentRate', label: '지급율', width: 55, align: 'right' as const },
  { key: 'paymentAmount', label: '지급액', width: 80, align: 'right' as const },
  { key: 'registerDate', label: '등록일자', width: 80 },
];

export default function RiskDeposit() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [summaryData, setSummaryData] = useState<any[]>([]);
  const [summaryTotalCount, setSummaryTotalCount] = useState(0);
  const [detailData, setDetailData] = useState<any[]>([]);
  const [detailTotalCount, setDetailTotalCount] = useState(0);
  const [startMonth, setStartMonth] = useState('');
  const [endMonth, setEndMonth] = useState('');

  const fetchData = () => {
    commissionApi.getReserve({
      storeCode: getStoreCode(orgValues),
      accumulationDate: startMonth?.replace(/-/g, '') || undefined,
      page: 0,
      size: 10000,
    }).then((res) => {
      const result = res.data?.content ?? res.data ?? [];
      const items = Array.isArray(result) ? result : [];
      setSummaryData(items);
      setSummaryTotalCount(res.data?.totalElements ?? items.length);
    });
  };

  const handleSearch = () => {
    setDetailData([]);
    setDetailTotalCount(0);
    fetchData();
  };

  const handleRowClick = (row: any) => {
    if (!row.employeeCode) return;
    commissionApi.getReserve({
      employeeCode: row.employeeCode,
      page: 0,
      size: 10000,
    }).then((res) => {
      const result = res.data?.content ?? res.data ?? [];
      const items = Array.isArray(result) ? result : [];
      setDetailData(items);
      setDetailTotalCount(items.length);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(summaryData, summaryColumns, '위험예치준비금_리치')}
        onExcelDownload={() => exportToExcel(summaryData, summaryColumns, '위험예치준비금_리치')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="기준년월" value={startMonth} onChange={setStartMonth} />
          <span style={{ margin: '0 4px' }}>~</span>
          <MonthFilter label="" value={endMonth} onChange={setEndMonth} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={summaryColumns} data={summaryData} title="위험예치준비금(리치) 요약" totalCount={summaryTotalCount} onRowClick={handleRowClick} />
      <BasicTable columns={detailColumns} data={detailData} title="위험예치준비금(리치) 상세" totalCount={detailTotalCount} />
    </div>
  );
}
