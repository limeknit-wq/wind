
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, CheckboxFilter } from '../../../components/shared/FilterField';
import { accountingApi } from '../../../api/6_accounting';
import { generateYearMonthOptions } from '../../../constants/options';

const columns = [
  { key: 'seqno', label: '순번' },
  { key: 'accyymm', label: '업적년월' },
  { key: 'cdDept', label: '부서코드' },
  { key: 'noEmp', label: '사원번호' },
  { key: 'nmKorname', label: '사원명' },
  { key: 'accountnum', label: '계좌번호' },
  { key: 'bankname', label: '은행명' },
  { key: 'depositor', label: '예금주' },
  { key: 'transferAmt', label: '이체금액' },
  { key: 'bonsaholdAmt', label: '본사보류액' },
  { key: 'payAmount', label: '지급금액' },
  { key: 'senderMemo', label: '보내는메모' },
  { key: 'receiveMemo', label: '받는메모' },
  { key: 'ynSend', label: '전송여부' },
  { key: 'etcRemark', label: '비고' },
];

export default function TransferFundStatement() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = (page = 0) => {
    accountingApi.getTransfers({ accyymm: performanceMonth, page, size: 20 }).then((res) => {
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
          <OrgFilter />
          <SelectFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} options={yearMonthOptions} />
          <CheckboxFilter label="지급제외" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="이전자금명세서" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
