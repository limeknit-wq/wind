
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter } from '../../../components/shared/FilterField';
import { commissionApi } from '../../../api/5_commission';
import { generateYearMonthOptions } from '../../../constants/options';

const columns = [
  { key: 'employeeCode', label: '사원코드' },
  { key: 'partnerCompany', label: '제휴사' },
  { key: 'policyNumber', label: '증권번호' },
  { key: 'contractor', label: '계약자' },
  { key: 'productName', label: '상품명' },
  { key: 'commissionName', label: '수수료명' },
  { key: 'commissionType', label: '수수료구분' },
  { key: 'paymentType', label: '지급구분' },
  { key: 'installment', label: '회차' },
  { key: 'paidPremium', label: '납입보험료' },
  { key: 'convertedPremium', label: '환산보험료' },
  { key: 'paymentRate', label: '지급율' },
  { key: 'paymentAmount', label: '지급액' },
  { key: 'contractDate', label: '계약일자' },
  { key: 'remarks', label: '비고' },
];

export default function DetailStd() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    commissionApi.getPaymentDetail({ paymentMonth: performanceMonth }).then((res) => {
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
      <DataTable columns={columns} data={data} title="지급상세내역(표준)" totalCount={totalCount} />
    </div>
  );
}
