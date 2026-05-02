import { useState, useCallback} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, TextFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { COMPLAINT_TYPE_OPTIONS, PROCESSING_STATUS_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'Number', label: '번호', width: 60 },
  { key: 'colUnnamed', label: '접수일', width: 100 },
  { key: 'complaintCategory', label: '등급분류', width: 100 },
  { key: 'colUnnamed3', label: '접수방법', width: 90 },
  { key: 'complaintType_Classification', label: '관련사항', width: 120 },
  { key: 'complaint', label: '접수사항', width: 200 },
  { key: 'relatedEmployeeCode', label: '관련사원', width: 100 },
  { key: 'progressStatus', label: '처리현황', width: 80 },
  { key: 'processingResult', label: '처리결과', width: 100 },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function ComplaintMgmt() {
  /* ── 필터 상태 ── */
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [complaintType, setComplaintType] = useState('');
  const [processingStatus, setProcessingStatus] = useState('');
  const [applicantName, setApplicantName] = useState('');
  const [complaintSubject, setComplaintSubject] = useState('');

  /* ── 테이블 상태 ── */
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(
    async (fetchPage?: number) => {
      try {
        const keyword = applicantName || complaintSubject || undefined;
        const res = await complianceApi.getComplaints({
      storeCode: getStoreCode(orgValues),
          complaintCategory: complaintType || undefined,
          status: processingStatus || undefined,
          startDate: startDate || undefined,
          endDate: endDate || undefined,
          keyword,
          page: fetchPage ?? page,
          size: 20,
        });
        const result = res.data as any;
        const content = result?.content ?? [];
        setData(content);
        setTotalCount(result?.totalElements ?? content.length);
        setTotalPages(result?.totalPages ?? 1);
      } catch {
        setData([]);
        setTotalCount(0);
        setTotalPages(0);
      }
    },
    [orgValues, startDate, endDate, complaintType, processingStatus, applicantName, complaintSubject, page],
  );

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <DateRangeFilter
            label="접수일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <TextFilter label="접수인" value={applicantName} onChange={setApplicantName} placeholder="접수인명" />
          <SelectFilter label="민원구분" options={COMPLAINT_TYPE_OPTIONS} value={complaintType} onChange={setComplaintType} />
          <SelectFilter label="처리상태" options={PROCESSING_STATUS_OPTIONS} value={processingStatus} onChange={setProcessingStatus} />
        </FilterRow>
        <FilterRow>
          <TextFilter label="접수사항" value={complaintSubject} onChange={setComplaintSubject} placeholder="접수사항 검색" width={300} />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        title="고충접수"
        totalCount={totalCount}
        currentPage={page}
        totalPages={totalPages}
        onPageChange={(p: number) => {
          setPage(p);
          fetchData(p);
        }}
      />
    </div>
  );
}
