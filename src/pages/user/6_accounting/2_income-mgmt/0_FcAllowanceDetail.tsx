import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { generateYearMonthOptions, EMPLOYEE_STATUS_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'performanceMonth', label: '업적년월', width: 80 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'commissionAlt', label: '원장수수료', width: 100, align: 'right' as const },
  { key: 'previousMonthUnrecoveredBalance', label: '전월미환수잔액', width: 110, align: 'right' as const },
  { key: 'achievementCommission2', label: '업적수수료(자동)', width: 110, align: 'right' as const },
  { key: 'commission3', label: '업적수수료(수동)', width: 110, align: 'right' as const },
  { key: 'taxDeduction', label: '유사수당(세금미공제)', width: 130, align: 'right' as const },
  { key: 'taxDeduction2', label: '유사수당(세금공제)', width: 120, align: 'right' as const },
  { key: 'taxDeduction3', label: '현금시책(세금미공제)', width: 130, align: 'right' as const },
  { key: 'taxDeduction4', label: '현금시책(세금공제)', width: 120, align: 'right' as const },
  { key: 'commission', label: '수수료계', width: 100, align: 'right' as const },
  { key: 'incomeTax', label: '소득세', width: 90, align: 'right' as const },
  { key: 'residentTax', label: '주민세', width: 90, align: 'right' as const },
  { key: 'paymentAmount', label: '차인지급액', width: 100, align: 'right' as const },
  { key: 'actualPayment', label: '실지급액', width: 100, align: 'right' as const },
  { key: 'branchCodeClosing', label: '지사마감', width: 70 },
  { key: 'closing', label: '본사마감', width: 70 },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function FcAllowanceDetail() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [employeeStatus, setEmployeeStatus] = useState('');
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    commissionApi.getPaymentBranchDetail({
      storeCode: getStoreCode(orgValues),
      performanceMonth: performanceMonth || undefined,
      headquartersCode: orgValues[1] || undefined,
      branchCode: orgValues[2] || undefined,
      subBranchCode: orgValues[3] || undefined,
      teamCode: orgValues[0] || undefined,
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
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
          <SelectFilter label="재적구분" value={employeeStatus} onChange={setEmployeeStatus} options={EMPLOYEE_STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="FC수당내역" totalCount={totalCount} />
    </div>
  );
}
