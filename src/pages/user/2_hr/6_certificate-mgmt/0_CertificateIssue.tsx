import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { CERTIFICATE_TYPE_OPTIONS, CERTIFICATE_STATUS_OPTIONS, CERTIFICATE_PUBLISH_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'documentNumber', label: '문서번호', width: 100 },
  { key: '_issueGroup', label: '발급 대상자', children: [
    { key: 'issueStoreName', label: '소속', width: 120 },
    { key: 'issueEmployeeCode', label: '사원코드', width: 90 },
    { key: 'issueEmployeeName', label: '사원명', width: 80 },
    { key: 'issueResidentNumber', label: '주민번호', width: 120 },
    { key: 'issuePosition', label: '직급', width: 70 },
    { key: 'issueJoinDate', label: '입사일자', width: 90 },
    { key: 'issueDateValue', label: '퇴사일자', width: 90 },
    { key: 'issueEmployeeType', label: '사원구분', width: 80 },
  ]},
  { key: 'certificateType', label: '증명서종류', width: 110 },
  { key: 'withholdingYn', label: '소득여부', width: 70 },
  { key: 'attributionStartMonth', label: 'From(귀속년월)', width: 100 },
  { key: 'attributionEndMonth', label: 'To(귀속년월)', width: 100 },
  { key: 'issuePurpose', label: '발급용도', width: 100 },
  { key: 'issueRecipient', label: '제출처', width: 100 },
  { key: 'remarks', label: '비고', width: 120 },
  { key: 'applicationStatus', label: '승인여부', width: 70 },
  { key: 'printYn', label: '출력', width: 50 },
  { key: '_approvalGroup', label: '승인자', children: [
    { key: 'approvalEmployeeCode', label: '사원코드', width: 90 },
    { key: 'approvalEmployeeName', label: '사원명', width: 80 },
    { key: 'approvalDate', label: '승인일자', width: 90 },
  ]},
  { key: '_applicationGroup', label: '신청자', children: [
    { key: 'applicationEmployeeCode', label: '사원코드', width: 90 },
    { key: 'applicationEmployeeName', label: '사원명', width: 80 },
  ]},
  { key: 'publishYn', label: '발행여부', width: 70 },
  { key: 'publishDate', label: '발행일자', width: 90 },
  { key: 'reprintApproval', label: '재출력승인', width: 80 },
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
  const [publishedYn, setPublishedYn] = useState('');
  const [issueEmployeeCode, setIssueEmployeeCode] = useState('');
  const [issueEmployeeName, setIssueEmployeeName] = useState('');

  const fetchData = (page = 0) => {
    hrApi.getCertificates({
      storeCode: getStoreCode(orgValues), page, size: 20,
      startDate: startDate.replace(/-/g, '') || undefined,
      endDate: endDate.replace(/-/g, '') || undefined,
      certificateType: certType || undefined,
      status: status || undefined,
      publishedYn: publishedYn || undefined,
      issueEmployeeCode: issueEmployeeCode || undefined,
      issueEmployeeName: issueEmployeeName || undefined,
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
          <TextFilter label="발급인코드" value={issueEmployeeCode} onChange={setIssueEmployeeCode} placeholder="사번" />
          <TextFilter label="발급인이름" value={issueEmployeeName} onChange={setIssueEmployeeName} placeholder="성명" />
          <DateRangeFilter label="신청일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="증명서종류" value={certType} onChange={setCertType} options={CERTIFICATE_TYPE_OPTIONS} />
          <SelectFilter label="신청상태" value={status} onChange={setStatus} options={CERTIFICATE_STATUS_OPTIONS} />
          <SelectFilter label="발행여부" value={publishedYn} onChange={setPublishedYn} options={CERTIFICATE_PUBLISH_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="증명서발급관리" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
