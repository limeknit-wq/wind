import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { PROCESSING_STATUS_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'documentType', label: '서류종류', width: 120 },
  { key: 'receiptDate', label: '접수일', width: 100 },
  { key: 'processDate', label: '처리일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function CourtDocs() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [status, setStatus] = useState('');

  const fetchData = async (page: number) => {
    try {
      const res = await hrApi.getCorpDocs({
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
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="상태" value={status} onChange={setStatus} options={PROCESSING_STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="법원서류관리"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
