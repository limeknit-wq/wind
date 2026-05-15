import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

const PROGRESS_STATUS_OPTIONS = [
  { value: '', label: '전체' },
  { value: '본사승인제외', label: '본사승인제외' },
  { value: '사업단처리', label: '사업단처리' },
  { value: '본사검토', label: '본사검토' },
  { value: '지점처리', label: '지점처리' },
];

const PROCESSING_RESULT_OPTIONS = [
  { value: '', label: '전체' },
  { value: '수용', label: '수용' },
  { value: '불수용', label: '불수용' },
  { value: '종결', label: '종결' },
];

const COMPLAINT_TYPE_OPTIONS = [
  { value: '', label: '전체' },
  { value: '대내', label: '대내' },
  { value: '대외', label: '대외' },
];

const REGISTRANT_BU_OPTIONS = [
  { value: '', label: '전체' },
];

/* ── 그리드 컬럼 (백엔드 응답 필드 기준) ── */
const columns = [
  { key: 'number', label: '접수번호', width: 80 },
  { key: 'receptionDate', label: '접수일', width: 100 },
  { key: 'progressStatus', label: '진행상태', width: 90 },
  { key: 'submissionDate', label: '제출기일', width: 100 },
  { key: 'processingResult', label: '처리결과', width: 80 },
  { key: 'closingDate', label: '종결일자', width: 100 },
  { key: 'receptionManager', label: '접수담당자', width: 100 },
  { key: 'complaintCategory', label: '민원구분', width: 80 },
  {
    key: 'complaintTypeGroup',
    label: '민원유형',
    children: [
      { key: 'complaintTypeMajor', label: '대분류', width: 120 },
      { key: 'complaintTypeMinor', label: '소분류', width: 120 },
    ],
  },
  { key: 'complaint', label: '민원인', width: 80 },
  { key: 'content', label: '요청내용', width: 200 },
  { key: 'relatedEmployeeCode', label: '관련사원코드', width: 100 },
  { key: 'receptionName', label: '접수처명', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 130 },
  { key: 'employeeCode', label: '등록자코드', width: 100 },
  { key: 'receptionPath', label: '접수경로', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function ComplaintMgmt() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [complainant, setComplainant] = useState('');
  const [startDate, setStartDate] = useState('2000-01-01');
  const [endDate, setEndDate] = useState('9999-12-31');
  const [progressStatus, setProgressStatus] = useState('');
  const [processingResult, setProcessingResult] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [complaintType, setComplaintType] = useState('');
  const [receptionOffice, setReceptionOffice] = useState('');
  const [registrantBu, setRegistrantBu] = useState('');
  const [relatedEmployee, setRelatedEmployee] = useState('');

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getComplaints({
          storeCode: getStoreCode(orgValues),
          complaintCategory: complaintType || undefined,
          status: progressStatus || undefined,
          startDate: startDate || undefined,
          endDate: endDate || undefined,
          keyword: complainant || relatedEmployee || undefined,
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
    [orgValues, complainant, relatedEmployee, startDate, endDate, progressStatus, complaintType, page],
  );

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SearchInput value={relatedEmployee} onChange={setRelatedEmployee} placeholder="관련임직원" />
        </FilterRow>
        <FilterRow>
          <TextFilter label="민원인" value={complainant} onChange={setComplainant} placeholder="" />
          <DateRangeFilter
            label="접수일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <SelectFilter label="민원구분" options={COMPLAINT_TYPE_OPTIONS} value={complaintType} onChange={setComplaintType} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="진행상태" options={PROGRESS_STATUS_OPTIONS} value={progressStatus} onChange={setProgressStatus} />
          <SelectFilter label="처리결과" options={PROCESSING_RESULT_OPTIONS} value={processingResult} onChange={setProcessingResult} />
          <TextFilter label="증권번호" value={policyNumber} onChange={setPolicyNumber} placeholder="" />
          <TextFilter label="접수처" value={receptionOffice} onChange={setReceptionOffice} placeholder="" />
          <SelectFilter label="등록자 사업단" options={REGISTRANT_BU_OPTIONS} value={registrantBu} onChange={setRegistrantBu} />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        title="민원현황"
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
