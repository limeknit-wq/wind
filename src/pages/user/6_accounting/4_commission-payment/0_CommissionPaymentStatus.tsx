import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { SelectFilter, TextFilter } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { generateYearMonthOptions } from '../../../../constants/options';

const columns = [
  { key: 'performanceMonth', label: '업적년월', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'category', label: '구분', width: 70 },
  { key: 'commission', label: '원장수수료', width: 100, align: 'right' as const },
  { key: 'paidCommission', label: '지급수수료', width: 100, align: 'right' as const },
  { key: 'branchCodeTotal', label: '지사수당합계', width: 110, align: 'right' as const },
  { key: 'incomeTax', label: '소득세', width: 90, align: 'right' as const },
  { key: 'residentTax', label: '주민세', width: 90, align: 'right' as const },
  { key: 'afterTaxPayment', label: '세후지급액', width: 100, align: 'right' as const },
  { key: 'advancePayment', label: '선지급액', width: 100, align: 'right' as const },
  { key: 'accumulationAmount', label: '적립금액', width: 100, align: 'right' as const },
  { key: 'actualPayment', label: '실지급액', width: 100, align: 'right' as const },
  { key: 'closing', label: '본사마감', width: 70 },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function CommissionPaymentStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    commissionApi.getPaymentBranchSummary({
      performanceMonth: performanceMonth || undefined,
      employeeCode: employeeCode || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? [];
      setData(items);
      setTotalCount(items.length);
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <SelectFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
          <TextFilter label="사원코드" value={employeeCode} onChange={setEmployeeCode} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="수수료지급현황" totalCount={totalCount} />
    </div>
  );
}
