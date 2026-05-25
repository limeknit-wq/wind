import { useState } from 'react';
import { mypageApi } from '../../../../api/0_mypage';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import { OrgFilter, DateRangeFilter, SearchInput, CheckboxFilter , getStoreCode } from '../../../../components/shared/FilterField';
import BasicTable from '../../../../components/shared/BasicTable';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'performMonth', label: '업적월', width: 90 },
  { key: 'empCode', label: '사원코드', width: 90 },
  { key: 'empName', label: '사원명', width: 80 },
  { key: 'status', label: '재적', width: 60 },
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
  status: '',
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

export default function CommissionUnit() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [empSearch, setEmpSearch] = useState('');
  const [excludeRetired, setExcludeRetired] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);

  const fetchData = async (page = 0) => {
    try {
      const res = await mypageApi.getCommissionUnit({
      storeCode: getStoreCode(orgValues), page, size: 20 });
      const result = res.data?.content ?? res.data ?? [];
      setData(Array.isArray(result) ? result : []);
      setTotalCount(res.data?.totalElements ?? (Array.isArray(result) ? result.length : 0));
      setTotalPages(res.data?.totalPages ?? 1);
      setCurrentPage(res.data?.currentPage ?? page);
    } catch (error) {
      console.error('Failed to fetch commission unit:', error);
    }
  };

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
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="업적년월"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            showQuickButtons
          />
          <span className="filter-label" style={{ marginLeft: 16 }}>사원</span>
          <SearchInput
            value={empSearch}
            onChange={setEmpSearch}
            placeholder="사원명 검색"
            width={140}
          onSearch={() => setEmployeeDialogOpen(true)} />
          <CheckboxFilter
            label=""
            checked={excludeRetired}
            onChange={setExcludeRetired}
            text="퇴직자 제외"
          />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={data}
        footerData={footerData}
        title="수수료내역조회(사업단)"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
          setEmployeeName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
