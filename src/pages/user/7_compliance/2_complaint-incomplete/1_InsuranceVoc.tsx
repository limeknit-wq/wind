import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

const RECEPTION_TYPE_OPTIONS = [
  { value: '', label: '전체' },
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

const COMPLAINT_CATEGORY_OPTIONS = [
  { value: '', label: '전체' },
];

const REQUEST_CONTENT_OPTIONS = [
  { value: '', label: '전체' },
];

/* ── 탭1: 민원현황 컬럼 (백엔드 응답 필드 기준) ── */
const complaintColumns = [
  { key: 'number', label: '번호', width: 60 },
  { key: 'receptionDate', label: '접수일', width: 100 },
  { key: 'complaintCategory', label: '민원구분', width: 80 },
  {
    key: 'complaintTypeGroup',
    label: '민원유형',
    children: [
      { key: 'complaintType_Classification', label: '대분류', width: 120 },
      { key: 'complaintType_Classification2', label: '소분류', width: 120 },
      { key: 'complaintType_Detail', label: '상세사유', width: 150 },
    ],
  },
  { key: 'complainant', label: '민원인', width: 80 },
  { key: 'requestContent', label: '요청내용', width: 200 },
  { key: 'relatedEmployeeCode', label: '관련사원코드', width: 100 },
  { key: 'processingResult', label: '처리결과', width: 80 },
  { key: 'closingDate', label: '종결일자', width: 100 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 130 },
  { key: 'matchingYn', label: '매칭여부', width: 80 },
  { key: 'unmatchedReason', label: '비매칭사유', width: 120 },
];

/* ── 탭2: 비매칭 조회 컬럼 (백엔드 응답 필드 기준) ── */
const unmatchedColumns = [
  { key: 'number', label: '번호', width: 60 },
  { key: 'unmatchedReason', label: '비매칭사유', width: 120 },
  { key: 'receptionDate', label: '접수일', width: 100 },
  { key: 'complaintCategory', label: '민원구분', width: 80 },
  {
    key: 'complaintTypeGroup',
    label: '민원유형',
    children: [
      { key: 'complaintType_Classification', label: '대분류', width: 120 },
      { key: 'complaintType_Classification2', label: '소분류', width: 120 },
      { key: 'complaintType_Detail', label: '상세사유', width: 150 },
    ],
  },
  { key: 'complainant', label: '민원인', width: 80 },
  { key: 'requestContent', label: '요청내용', width: 200 },
  { key: 'relatedEmployeeCode', label: '관련사원코드', width: 100 },
  { key: 'processingResult', label: '처리결과', width: 80 },
  { key: 'closingDate', label: '종결일자', width: 100 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 130 },
  { key: 'matchingYn', label: '매칭여부', width: 80 },
];

type TabType = 'complaint' | 'unmatched';

export default function InsuranceVoc() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [complainant, setComplainant] = useState('');
  const [relatedEmployee, setRelatedEmployee] = useState('');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-06-30');
  const [receptionType, setReceptionType] = useState('');
  const [processingResult, setProcessingResult] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [complaintType, setComplaintType] = useState('');
  const [complaintCategory, setComplaintCategory] = useState('');
  const [requestContent, setRequestContent] = useState('');
  const [activeTab, setActiveTab] = useState<TabType>('complaint');

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getInsuranceCompanyComplaints({
          storeCode: getStoreCode(orgValues),
          complaintCategory: complaintType || undefined,
          processingCategory: processingResult || undefined,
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
    [orgValues, complainant, relatedEmployee, startDate, endDate, complaintType, processingResult, page],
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
        </FilterRow>
        <FilterRow>
          <TextFilter label="민원인" value={complainant} onChange={setComplainant} placeholder="" />
          <SearchInput value={relatedEmployee} onChange={setRelatedEmployee} placeholder="관련임직원" />
          <DateRangeFilter
            label="접수일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="접수처" options={RECEPTION_TYPE_OPTIONS} value={receptionType} onChange={setReceptionType} />
          <SelectFilter label="처리결과" options={PROCESSING_RESULT_OPTIONS} value={processingResult} onChange={setProcessingResult} />
          <TextFilter label="증권번호" value={policyNumber} onChange={setPolicyNumber} placeholder="" />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="민원구분" options={COMPLAINT_TYPE_OPTIONS} value={complaintType} onChange={setComplaintType} />
          <SelectFilter label="민원유형" options={COMPLAINT_CATEGORY_OPTIONS} value={complaintCategory} onChange={setComplaintCategory} />
          <SelectFilter label="요청내용" options={REQUEST_CONTENT_OPTIONS} value={requestContent} onChange={setRequestContent} />
        </FilterRow>
      </FilterArea>

      <div className="toggle-tabs">
        <button className={`btn btn-sm ${activeTab === 'complaint' ? 'btn-primary' : 'btn-outline-secondary'}`} onClick={() => setActiveTab('complaint')}>
          민원현황
        </button>
        <button className={`btn btn-sm ${activeTab === 'unmatched' ? 'btn-primary' : 'btn-outline-secondary'}`} onClick={() => setActiveTab('unmatched')}>
          비매칭 조회
        </button>
      </div>

      <DataTable
        columns={activeTab === 'complaint' ? complaintColumns : unmatchedColumns}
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
