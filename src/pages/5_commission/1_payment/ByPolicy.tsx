
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';
import { commissionApi } from '../../../api/5_commission';
import { generateYearMonthOptions } from '../../../constants/options';

const columns = [
  { key: 'employeeCode', label: '사원코드' },
  { key: 'insuranceCompanyCode', label: '보험사코드' },
  { key: 'policyNumber', label: '증권번호' },
  { key: 'contractStatus', label: '계약상태' },
  { key: 'installment', label: '회차' },
  { key: 'commissionName', label: '수수료명' },
  { key: 'paymentAmount', label: '지급액' },
  { key: 'paymentRate', label: '지급율' },
  { key: 'maintenancePaymentRate', label: '유지지급율' },
  { key: 'remarks', label: '비고' },
];

export default function ByPolicy() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    commissionApi.getPaymentByPolicy({ paymentMonth: performanceMonth }).then((res) => {
      setData(res.data);
      setTotalCount(res.data.length);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <SelectFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="지급수수료증번별현황" totalCount={totalCount} />
    </div>
  );
}
