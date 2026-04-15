import { useState, useEffect } from 'react';
import { mypageApi } from '../../../api/0_mypage';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import { DateRangeFilter } from '../../../components/shared/FilterField';
import DataTable from '../../../components/shared/DataTable';

const columns = [
  { key: 'performMonth', label: '업적월', width: 90 },
  { key: 'empCode', label: '사원코드', width: 90 },
  { key: 'empName', label: '사원명', width: 80 },
  {
    key: 'newContract',
    label: '신계약',
    children: [
      { key: 'newCount', label: '건', width: 50 },
      { key: 'newPremium', label: '환보험료', width: 100 },
    ],
  },
  {
    key: 'keepContract',
    label: '유지계약',
    children: [
      { key: 'keepCount', label: '건', width: 50 },
      { key: 'keepPremium', label: '환보험료', width: 100 },
    ],
  },
  { key: 'cancelCount', label: '해약건수', width: 70 },
  { key: 'preTaxAmount', label: '세전지급액', width: 100 },
  { key: 'tax', label: '세금', width: 80 },
  { key: 'netPay', label: '실지급', width: 100 },
  { key: 'afterTaxDeduct', label: '세후지급공제', width: 100 },
  { key: 'monthlyRecovery', label: '당월환수액', width: 100 },
  { key: 'recoveryBalance', label: '환수잔액', width: 100 },
  { key: 'detail', label: '상세보기', width: 70 },
];

const footerData: Record<string, any> = {
  performMonth: '합계',
  empCode: '',
  empName: '',
  newCount: 0,
  newPremium: 0,
  keepCount: 0,
  keepPremium: 0,
  cancelCount: 0,
  preTaxAmount: 0,
  tax: 0,
  netPay: 0,
  afterTaxDeduct: 0,
  monthlyRecovery: 0,
  recoveryBalance: 0,
  detail: '',
};

export default function CommissionPersonal() {
  const [startDate, setStartDate] = useState('2026-02-01');
  const [endDate, setEndDate] = useState('2026-02-28');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);

  const fetchData = async (page = 0) => {
    try {
      const res = await mypageApi.getCommission({ page, size: 20 });
      const result = res.data?.content ?? res.data ?? [];
      setData(Array.isArray(result) ? result : []);
      setTotalCount(res.data?.totalElements ?? (Array.isArray(result) ? result.length : 0));
      setTotalPages(res.data?.totalPages ?? 1);
      setCurrentPage(res.data?.currentPage ?? page);
    } catch (error) {
      console.error('Failed to fetch commission personal:', error);
    }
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
      <FilterArea onSearch={handleSearch} showCsv>
        <FilterRow>
          <DateRangeFilter
            label="업적년월"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            showQuickButtons
          />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        footerData={footerData}
        title="수수료내역조회(본인)"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
