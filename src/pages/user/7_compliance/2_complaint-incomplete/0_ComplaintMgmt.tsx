import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, DateRangeFilter, SelectFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

/* ── 민원구분 ── */
const COMPLAINT_CATEGORY_OPTIONS = [
  { value: '', label: '전체' },
  { value: '대내', label: '대내' },
  { value: '대외', label: '대외' },
];

/* ── 민원유형 1차(대분류) ── */
const COMPLAINT_TYPE_MAJOR_OPTIONS = [
  { value: '', label: '전체' },
  { value: '불완전판매', label: '불완전판매' },
  { value: '보험업위반', label: '보험업위반' },
  { value: '위해촉', label: '위해촉' },
  { value: '수수료/시책', label: '수수료/시책' },
  { value: '기타', label: '기타' },
];

/* ── 민원유형 2차(소분류) — 대분류별 ── */
const COMPLAINT_TYPE_MINOR_MAP: Record<string, { value: string; label: string }[]> = {
  '불완전판매': [
    { value: '', label: '전체' },
    { value: '상품설명위반', label: '상품설명위반' },
    { value: '자필미서명', label: '자필미서명' },
    { value: '기초서류미교부', label: '기초서류미교부' },
    { value: '기타', label: '기타' },
  ],
  '보험업위반': [
    { value: '', label: '전체' },
    { value: '경유/무자격모집', label: '경유/무자격모집' },
    { value: '특별이익제공', label: '특별이익제공' },
    { value: '부당승환', label: '부당승환' },
    { value: '작성계약(계약자미동의)', label: '작성계약(계약자미동의)' },
    { value: '미인가안내장', label: '미인가안내장' },
    { value: '명함', label: '명함' },
    { value: '사용위반(사칭)', label: '사용위반(사칭)' },
    { value: '기타', label: '기타' },
  ],
  '위해촉': [
    { value: '', label: '전체' },
    { value: '위촉계약서', label: '위촉계약서' },
    { value: '부당스카우트', label: '부당스카우트' },
    { value: '부당해촉', label: '부당해촉' },
    { value: '보험사미해촉', label: '보험사미해촉' },
    { value: '보증보험', label: '보증보험' },
    { value: '기타', label: '기타' },
  ],
  '수수료/시책': [
    { value: '', label: '전체' },
    { value: '착오지급', label: '착오지급' },
    { value: '미지급', label: '미지급' },
    { value: '부당환수', label: '부당환수' },
    { value: '기타', label: '기타' },
  ],
  '기타': [
    { value: '', label: '전체' },
    { value: '세금관련', label: '세금관련' },
    { value: '수금이관불만', label: '수금이관불만' },
    { value: '부당채권집행', label: '부당채권집행' },
    { value: '개인정보관련', label: '개인정보관련' },
    { value: '기타', label: '기타' },
  ],
};

/* ── 진행상태 ── */
const PROGRESS_STATUS_OPTIONS = [
  { value: '', label: '본사승인제외' },
  { value: '전체', label: '전체' },
  { value: '지점처리', label: '지점처리' },
  { value: '본사접수', label: '본사접수' },
  { value: '사업단처리', label: '사업단처리' },
  { value: '본사검토', label: '본사검토' },
  { value: '본사승인', label: '본사승인' },
  { value: '반려', label: '반려' },
];

/* ── 처리결과 ── */
const PROCESSING_RESULT_OPTIONS = [
  { value: '', label: '전체' },
  { value: '종결', label: '종결' },
  { value: '불수용', label: '불수용' },
  { value: '합의(일부수용)', label: '합의(일부수용)' },
  { value: '민원취하', label: '민원취하' },
  { value: '수용', label: '수용' },
  { value: '진행', label: '진행' },
];

/* ── 등록자 사업단 ── */
const REGISTRANT_BU_OPTIONS = [
  { value: '', label: '전체' },
  { value: '본사', label: '본사' },
  { value: '본사아님', label: '본사아님' },
];

/* ── 그리드 컬럼 (txt + 스크린샷 기준) ── */
const columns = [
  { key: 'number', label: '접수번호', width: 80 },
  { key: 'receptionDate', label: '접수일', width: 100 },
  { key: 'progressStatus', label: '진행상태', width: 90 },
  { key: 'submissionDate', label: '제출기일', width: 100 },
  { key: 'processingResult', label: '처리결과', width: 80 },
  { key: 'closingDate', label: '종결일자', width: 100 },
  { key: 'buManager', label: '사업단담당자', width: 100 },
  { key: 'complaintCategory', label: '민원구분', width: 80 },
  {
    key: 'complaintTypeGroup',
    label: '민원유형',
    children: [
      { key: 'complaintTypeMajor', label: '대분류', width: 120 },
      { key: 'complaintTypeMinor', label: '소분류', width: 120 },
    ],
  },
  { key: 'complainant', label: '민원인', width: 80 },
  { key: 'content', label: '요청내용', width: 200 },
  {
    key: 'relatedEmployeeGroup',
    label: '관련임직원',
    children: [
      { key: 'relatedBuName', label: '사업단명', width: 100 },
      { key: 'relatedEmployeeName', label: '사원명', width: 80 },
    ],
  },
  { key: 'receptionName', label: '접수처명', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 130 },
  {
    key: 'registrantGroup',
    label: '등록자',
    children: [
      { key: 'registrantBuName', label: '사업단명', width: 100 },
      { key: 'registrantEmployeeName', label: '사원명', width: 80 },
    ],
  },
  { key: 'receptionPath', label: '접수경로', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function ComplaintMgmt() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [complainant, setComplainant] = useState('');
  const [startDate, setStartDate] = useState('2000-01-01');
  const [endDate, setEndDate] = useState('9999-12-31');
  const [complaintCategory, setComplaintCategory] = useState('');
  const [complaintTypeMajor, setComplaintTypeMajor] = useState('');
  const [complaintTypeMinor, setComplaintTypeMinor] = useState('');
  const [progressStatus, setProgressStatus] = useState('');
  const [processingResult, setProcessingResult] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [receptionOffice, setReceptionOffice] = useState('');
  const [registrantBu, setRegistrantBu] = useState('');
  const [relatedEmployee, setRelatedEmployee] = useState('');

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  // 대분류 변경 시 소분류 초기화
  const handleMajorChange = (v: string) => {
    setComplaintTypeMajor(v);
    setComplaintTypeMinor('');
  };

  const minorOptions = complaintTypeMajor
    ? (COMPLAINT_TYPE_MINOR_MAP[complaintTypeMajor] || [{ value: '', label: '전체' }])
    : [{ value: '', label: '전체' }];

  const fetchData = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getComplaints({
          storeCode: getStoreCode(orgValues),
          complaintCategory: complaintCategory || undefined,
          complaintTypeMajor: complaintTypeMajor || undefined,
          complaintTypeMinor: complaintTypeMinor || undefined,
          progressStatus: progressStatus || undefined,
          processingResult: processingResult || undefined,
          policyNumber: policyNumber || undefined,
          receptionOffice: receptionOffice || undefined,
          registrantBu: registrantBu || undefined,
          complainant: complainant || undefined,
          relatedEmployee: relatedEmployee || undefined,
          startDate: startDate || undefined,
          endDate: endDate || undefined,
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
    [orgValues, complainant, relatedEmployee, startDate, endDate, progressStatus, processingResult,
     complaintCategory, complaintTypeMajor, complaintTypeMinor, policyNumber, receptionOffice, registrantBu, page],
  );

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  /* 접수일자 프리셋 버튼 */
  const setDatePreset = (preset: string) => {
    const now = new Date();
    const y = now.getFullYear();
    const m = now.getMonth(); // 0-based
    switch (preset) {
      case '당월': {
        setStartDate(`${y}-${String(m + 1).padStart(2, '0')}-01`);
        setEndDate(`${y}-${String(m + 1).padStart(2, '0')}-${new Date(y, m + 1, 0).getDate()}`);
        break;
      }
      case '당분기': {
        const qStart = Math.floor(m / 3) * 3;
        setStartDate(`${y}-${String(qStart + 1).padStart(2, '0')}-01`);
        setEndDate(`${y}-${String(qStart + 3).padStart(2, '0')}-${new Date(y, qStart + 3, 0).getDate()}`);
        break;
      }
      case '전반기': {
        setStartDate(`${y}-01-01`);
        setEndDate(`${y}-06-30`);
        break;
      }
      case '전체': {
        setStartDate('2000-01-01');
        setEndDate('9999-12-31');
        break;
      }
    }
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
          <div style={{ display: 'flex', gap: '2px', alignItems: 'center' }}>
            {['당월', '당분기', '전반기', '전체'].map((p) => (
              <button key={p} className="filter-preset-btn" onClick={() => setDatePreset(p)}
                style={{ padding: '2px 6px', fontSize: '11px', cursor: 'pointer' }}>{p}</button>
            ))}
          </div>
          <SelectFilter label="민원구분" options={COMPLAINT_CATEGORY_OPTIONS} value={complaintCategory} onChange={setComplaintCategory} />
          <SelectFilter label="민원유형" options={COMPLAINT_TYPE_MAJOR_OPTIONS} value={complaintTypeMajor} onChange={handleMajorChange} />
          <SelectFilter label="" options={minorOptions} value={complaintTypeMinor} onChange={setComplaintTypeMinor} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="진행상태" options={PROGRESS_STATUS_OPTIONS} value={progressStatus} onChange={setProgressStatus} />
          <SelectFilter label="처리결과" options={PROCESSING_RESULT_OPTIONS} value={processingResult} onChange={setProcessingResult} />
          <TextFilter label="증권번호" value={policyNumber} onChange={setPolicyNumber} placeholder="" />
          <TextFilter label="접수처" value={receptionOffice} onChange={setReceptionOffice} placeholder="" />
          <SelectFilter label="등록자 사업단" options={REGISTRANT_BU_OPTIONS} value={registrantBu} onChange={setRegistrantBu} />
        </FilterRow>
      </FilterArea>

      <BasicTable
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
