
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';

const columns = [
  { key: 'performanceMonth', label: '업적월', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'employmentStatus', label: '재직', width: 50 },
  { key: 'newContractCount', label: '건(신계약)', width: 75, align: 'right' as const },
  { key: 'newContractPremium', label: '월보험료(신계약)', width: 110, align: 'right' as const },
  { key: 'maintenanceContractCount', label: '건(유지계약)', width: 80, align: 'right' as const },
  { key: 'maintenanceContractPremium', label: '월보험료(유지계약)', width: 115, align: 'right' as const },
  { key: 'cancellationCount', label: '해약건수', width: 65, align: 'right' as const },
  { key: 'preTaxPayment', label: '세전지급액', width: 85, align: 'right' as const },
  { key: 'tax', label: '세금', width: 75, align: 'right' as const },
  { key: 'actualPayment', label: '실지급', width: 80, align: 'right' as const },
  { key: 'otherDeductionAfterTax', label: '세후지급공제', width: 90, align: 'right' as const },
  { key: 'currentMonthRefundAmount', label: '당월환수액', width: 85, align: 'right' as const },
  { key: 'currentMonthUnrecoveredBalance', label: '환수잔액', width: 80, align: 'right' as const },
];

export default function AllowanceBu() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [startMonth, setStartMonth] = useState('');
  const [endMonth, setEndMonth] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');

  const handleMonthQuick = (type: string) => {
    const d = new Date();
    const fmt = (dt: Date) => `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, '0')}`;
    if (type === '당월') { setStartMonth(fmt(d)); setEndMonth(fmt(d)); }
    else if (type === '전월') { d.setMonth(d.getMonth() - 1); setStartMonth(fmt(d)); setEndMonth(fmt(d)); }
    else if (type === '전전월') { d.setMonth(d.getMonth() - 2); setStartMonth(fmt(d)); setEndMonth(fmt(d)); }
    else if (type === '전체') { setStartMonth(''); setEndMonth(''); }
  };

  const handleSearch = async () => {
    const storeCode = getStoreCode(orgValues);
    const res = await commissionApi.getSummary({
      performanceMonth: startMonth.replace(/-/g, ''),
      performanceMonthTo: endMonth.replace(/-/g, '') || undefined,
      storeCode: storeCode || undefined,
      employeeCode: employeeCode || undefined,
      activeOnly: 'Y',
      size: 10000,
    });
    const content = (res.data.content || []).map((row: any) => ({
      ...row,
      tax: (row.incomeTax || 0) + (row.residentTax || 0),
    }));
    setData(content);
    setTotalCount(res.data.totalElements || 0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '수당명세서_사업단')}
        onExcelDownload={() => exportToExcel(data, columns, '수당명세서_사업단')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="업적년월" value={startMonth} onChange={setStartMonth} />
          <span style={{ margin: '0 4px' }}>~</span>
          <MonthFilter label="" value={endMonth} onChange={setEndMonth} />
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('당월')}>당월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전월')}>전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전전월')}>전전월</button>
          <button type="button" className="btn btn-sm" onClick={() => handleMonthQuick('전체')}>전체</button>
          <span className="filter-label">사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="수당명세서(사업단)" totalCount={totalCount} />
    </div>
  );
}
