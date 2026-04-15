
import { useState, useEffect} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter , getStoreCode } from '../../../components/shared/FilterField';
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
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = (page = 0) => {
    commissionApi.getSummary({
      storeCode: getStoreCode(orgValues), performanceMonth, page, size: 20 }).then((res) => {
      const result = res.data?.content ?? res.data ?? [];
      setData(Array.isArray(result) ? result : []);
      setTotalCount(res.data?.totalElements ?? (Array.isArray(result) ? result.length : 0));
      setTotalPages(res.data?.totalPages ?? 1);
      setCurrentPage(res.data?.currentPage ?? page);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData(0);
  };

  const handlePageChange = (page: number) => {
    fetchData(page);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="설계사별현황" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
