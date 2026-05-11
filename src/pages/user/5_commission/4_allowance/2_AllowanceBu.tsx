
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';

const columns = [
  { key: 'performanceMonth', label: '업적월', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'employmentStatus', label: '재직', width: 50 },
  { key: 'newContractCount', label: '건(신계약)', width: 75, align: 'right' as const },
  { key: 'newContractMonthlyPremium', label: '월보험료(신계약)', width: 110, align: 'right' as const },
  { key: 'retentionContractCount', label: '건(유지계약)', width: 80, align: 'right' as const },
  { key: 'retentionContractMonthlyPremium', label: '월보험료(유지계약)', width: 115, align: 'right' as const },
  { key: 'cancellationCount', label: '해약건수', width: 65, align: 'right' as const },
  { key: 'preTaxPayment', label: '세전지급액', width: 85, align: 'right' as const },
  { key: 'tax', label: '세금', width: 70, align: 'right' as const },
  { key: 'actualPayment', label: '실지급', width: 75, align: 'right' as const },
  { key: 'afterTaxDeduction', label: '세후지급공제', width: 90, align: 'right' as const },
  { key: 'currentMonthRefundAmount', label: '당월환수액', width: 85, align: 'right' as const },
  { key: 'unrecoveredBalance', label: '환수잔액', width: 80, align: 'right' as const },
  { key: 'detailView', label: '상세보기', width: 65 },
];

export default function AllowanceBu() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [startMonth, setStartMonth] = useState('');
  const [endMonth, setEndMonth] = useState('');

  const handleSearch = async () => {
    const storeCode = getStoreCode(orgValues);
    const res = await commissionApi.getSummary({
      performanceMonth: startMonth.replace('-', ''),
      storeCode: storeCode || undefined,
      activeOnly: 'Y',
      size: 10000,
    });
    setData(res.data.content || []);
    setTotalCount(res.data.totalElements || 0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="업적년월" value={startMonth} onChange={setStartMonth} />
          <span style={{ margin: '0 4px' }}>~</span>
          <MonthFilter label="" value={endMonth} onChange={setEndMonth} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="수당명세서(사업단)" totalCount={totalCount} />
    </div>
  );
}
