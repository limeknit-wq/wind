
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { exportToExcel, exportToCsv } from '../../../../utils/exportUtils';

const columns = [
  { key: 'performanceMonth', label: '업적월', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'employmentStatus', label: '재직', width: 50 },
  { key: 'newContractCount', label: '건(신계약)', width: 75, align: 'right' as const },
  { key: 'newContractPremium', label: '보험료(신계약)', width: 100, align: 'right' as const },
  { key: 'maintenanceContractCount', label: '건(유지계약)', width: 80, align: 'right' as const },
  { key: 'maintenanceContractPremium', label: '보험료(유지계약)', width: 105, align: 'right' as const },
  { key: 'cancellationCount', label: '해약건수', width: 65, align: 'right' as const },
  { key: 'paidCommission', label: '지급수수료', width: 85, align: 'right' as const },
  { key: 'preTaxPayment', label: '세전지급액', width: 85, align: 'right' as const },
  { key: 'incomeTax', label: '소득세', width: 70, align: 'right' as const },
  { key: 'residentTax', label: '주민세', width: 70, align: 'right' as const },
  { key: 'afterTaxPayment', label: '세후지급액', width: 85, align: 'right' as const },
  { key: 'actualPayment', label: '실지급', width: 75, align: 'right' as const },
  { key: 'currentMonthRefundAmount', label: '당월환수액', width: 85, align: 'right' as const },
  { key: 'currentMonthUnrecoveredBalance', label: '환수잔액', width: 80, align: 'right' as const },
];

export default function AllowanceBuPeriod() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [viewMonth, setViewMonth] = useState('');
  const [excludeRetired, setExcludeRetired] = useState(true);

  const handleSearch = async () => {
    const storeCode = getStoreCode(orgValues);
    const res = await commissionApi.getSummary({
      performanceMonth: viewMonth.replace(/-/g, ''),
      storeCode: storeCode || undefined,
      activeOnly: excludeRetired ? 'Y' : undefined,
      size: 10000,
    });
    setData(res.data.content || []);
    setTotalCount(res.data.totalElements || 0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv
        onCsvDownload={() => exportToCsv(data, columns, '수당명세서_사업단_시점별')}
        onExcelDownload={() => exportToExcel(data, columns, '수당명세서_사업단_시점별')}
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="조회시점반영" value={viewMonth} onChange={setViewMonth} />
          <CheckboxFilter label="퇴직자 제외" checked={excludeRetired} onChange={setExcludeRetired} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="수당명세서(사업단)_시점별" totalCount={totalCount} />
    </div>
  );
}
