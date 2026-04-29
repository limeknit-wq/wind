import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { CERTIFICATE_TYPE_OPTIONS, PROCESSING_STATUS_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'certificateType', label: '증명서종류', width: 120 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'issueDate', label: '발급일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
];

export default function CertificateIssue() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [certType, setCertType] = useState('');
  const [status, setStatus] = useState('');

  const fetchData = (page = 0) => {
    hrApi.getCertificates({
      storeCode: getStoreCode(orgValues), page, size: 20 }).then((res) => {
      const result = res.data as any;
      setData(result.content ?? result);
      setTotalCount(result.totalElements ?? (result.content ?? result).length);
      setTotalPages(Math.ceil((result.totalElements ?? (result.content ?? result).length) / 20));
      setCurrentPage(page);
    });
  };

  const handleSearch = () => {
    fetchData(0);
  };

  const handlePageChange = (page: number) => {
    fetchData(page);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="신청기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="증명서종류" value={certType} onChange={setCertType} options={CERTIFICATE_TYPE_OPTIONS} />
          <SelectFilter label="상태" value={status} onChange={setStatus} options={PROCESSING_STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="증명서발급관리" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
