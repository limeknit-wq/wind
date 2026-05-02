import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { CERTIFICATE_TYPE_OPTIONS, PROCESSING_STATUS_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'certificateType', label: '증명서종류', width: 100 },
  { key: 'documentNumber', label: '문서번호', width: 100 },
  { key: 'requestDate', label: '신청일', width: 90 },
  { key: 'applicationEmployeeCode', label: '신청자코드', width: 90 },
  { key: 'applicationEmployeeName', label: '신청자', width: 70 },
  { key: 'issueEmployeeCode', label: '발급대상코드', width: 90 },
  { key: 'issueEmployeeName', label: '발급대상', width: 70 },
  { key: 'issueJoinDate', label: '입사일', width: 90 },
  { key: 'issueDateValue', label: '발급일', width: 90 },
  { key: 'applicationStatus', label: '상태', width: 70 },
  { key: 'approvalDate', label: '승인일', width: 90 },
  { key: 'publishYn', label: '출력여부', width: 60 },
  { key: 'publishDate', label: '출력일', width: 90 },
  { key: 'attributionStartMonth', label: '귀속시작월', width: 80 },
  { key: 'attributionEndMonth', label: '귀속종료월', width: 80 },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function CertificateIssue() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [certType, setCertType] = useState('');
  const [status, setStatus] = useState('');

  const fetchData = (page = 0) => {
    hrApi.getCertificates({
      storeCode: getStoreCode(orgValues), page, size: 20,
      startDate: startDate.replace(/-/g, '') || undefined,
      endDate: endDate.replace(/-/g, '') || undefined,
      certificateType: certType || undefined,
      status: status || undefined,
    }).then((res) => {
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
