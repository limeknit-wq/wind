import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, TextFilter, DateRangeFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'guaranteeType', label: '보증종류', width: 100 },
  { key: 'guaranteeNo', label: '보증번호', width: 120 },
  { key: 'guaranteeAmount', label: '보증금액', width: 120 },
  { key: 'changeDate', label: '변경일', width: 100 },
  { key: 'changeContent', label: '변경내용', width: 150 },
];

export default function GuaranteeHistory() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [employeeName, setEmployeeName] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');

  const fetchData = async (page: number) => {
    try {
      const res = await complianceApi.getGuaranteeHistory({
      storeCode: getStoreCode(orgValues), page, size: 20 });
      setData(res.data.content || []);
      setTotalCount(res.data.totalElements || 0);
      setTotalPages(res.data.totalPages || 0);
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
          <TextFilter label="사원명" value={employeeName} onChange={setEmployeeName} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="재정보증이력조회"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
