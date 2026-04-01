
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';
import { commissionApi } from '../../../api/5_commission';
import { generateYearMonthOptions } from '../../../constants/options';

const columns = [
  { key: 'employeeCode', label: '사원코드' },
  { key: 'performanceMonth', label: '업적년월' },
  { key: 'paymentType', label: '지급구분' },
  { key: 'newContractCount', label: '신계약건수' },
  { key: 'newContractPremium', label: '신계약보험료' },
  { key: 'paidCommission', label: '지급수수료' },
  { key: 'refundCommission', label: '환수수수료' },
  { key: 'preTaxPayment', label: '세전지급액' },
  { key: 'incomeTax', label: '소득세' },
  { key: 'residentTax', label: '주민세' },
  { key: 'afterTaxPayment', label: '세후지급액' },
  { key: 'actualPayment', label: '실지급액' },
  { key: 'previousMonthUnrecoveredBalance', label: '전월미환수잔액' },
  { key: 'currentMonthRefundAmount', label: '당월환수금액' },
  { key: 'currentMonthUnrecoveredBalance', label: '당월미환수잔액' },
];

export default function AgentStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    commissionApi.getSummary({ paymentMonth: performanceMonth }).then((res) => {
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
      <DataTable columns={columns} data={data} title="설계사별현황" totalCount={totalCount} />
    </div>
  );
}
