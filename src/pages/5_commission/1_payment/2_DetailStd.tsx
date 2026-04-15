
import { useState, useEffect} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter , getStoreCode } from '../../../components/shared/FilterField';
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
  const [totalPages, setTotalPages] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = (page = 0) => {
    commissionApi.getPaymentDetail({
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
      <DataTable columns={columns} data={data} title="지급상세내역(표준)" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
