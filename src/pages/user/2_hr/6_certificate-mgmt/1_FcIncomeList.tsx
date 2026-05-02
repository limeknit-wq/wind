import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, MonthFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'storeName', label: '소속', width: 100 },
  { key: 'attributionMonth', label: '귀속월', width: 80 },
  { key: 'paymentMonth', label: '지급월', width: 90 },
  { key: 'taxBase', label: '과세표준', width: 110, align: 'right' as const },
  { key: 'incomeTax', label: '소득세', width: 100, align: 'right' as const },
  { key: 'residentTax', label: '주민세', width: 100, align: 'right' as const },
  { key: 'taxTotal', label: '세액합계', width: 100, align: 'right' as const },
  { key: 'foreignNational', label: '내/외국인', width: 70 },
];

export default function FcIncomeList() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startMonth, setStartMonth] = useState('');
  const [endMonth, setEndMonth] = useState('');

  const fetchData = async (page = 0) => {
    try {
      const res = await hrApi.getFcIncomeReport({
        storeCode: getStoreCode(orgValues), page, size: 20,
        startDate: startMonth ? startMonth.replace('-', '') : undefined,
        endDate: endMonth ? endMonth.replace('-', '') : undefined,
      });
      const result = res.data as any;
      setData(result.content ?? result);
      setTotalCount(result.totalElements ?? (result.content ?? result).length);
      setTotalPages(Math.ceil((result.totalElements ?? (result.content ?? result).length) / 20));
      setCurrentPage(page);
    } catch (e) {
      console.error(e);
    }
  };

  const handleSearch = () => fetchData(0);
  const handlePageChange = (page: number) => fetchData(page);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="귀속시작월" value={startMonth} onChange={setStartMonth} />
          <MonthFilter label="귀속종료월" value={endMonth} onChange={setEndMonth} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="FC소득신고리스트" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
