
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';
import { commissionApi } from '../../../api/5_commission';
import { generateYearMonthOptions } from '../../../constants/options';

const columns = [
  { key: 'employeeCode', label: '사원코드' },
  { key: 'accumulationDate', label: '적립일자' },
  { key: 'accumulationType', label: '적립구분' },
  { key: 'headquartersCode', label: '본부코드' },
  { key: 'preTaxTotalPayment', label: '세전지급총액' },
  { key: 'accumulationTargetAmount', label: '적립대상금액' },
  { key: 'amount', label: '금액' },
  { key: 'repaymentDate', label: '재지급일' },
  { key: 'remarks', label: '비고' },
];

export default function RiskDepositBalance() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    commissionApi.getReserve({ accumulationDate: performanceMonth }).then((res) => {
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
      <DataTable columns={columns} data={data} title="위험예치준비금대차(리치)" totalCount={totalCount} />
    </div>
  );
}
