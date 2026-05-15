import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

/* ── 접수처 (보험사 목록) ── */
const RECEPTION_OPTIONS = [
  { value: '', label: '전체' },
  { value: 'ISR101', label: '교보생명' },
  { value: 'ISR102', label: 'DB생명' },
  { value: 'ISR103', label: '동양생명' },
  { value: 'ISR104', label: '흥국생명' },
  { value: 'ISR106', label: '미래에셋생명' },
  { value: 'ISR107', label: '한화생명' },
  { value: 'ISR108', label: '삼성생명' },
  { value: 'ISR109', label: 'AIA생명' },
  { value: 'ISR112', label: '메트라이프' },
  { value: 'ISR114', label: '라이나생명' },
  { value: 'ISR116', label: 'NH생명' },
  { value: 'ISR117', label: '푸본현대생명' },
  { value: 'ISR118', label: '신한라이프' },
  { value: 'ISR121', label: '푸르덴셜생명' },
  { value: 'ISR201', label: 'KB손보' },
  { value: 'ISR202', label: 'DB손보' },
  { value: 'ISR205', label: '메리츠화재' },
  { value: 'ISR206', label: '한화손보' },
  { value: 'ISR207', label: '현대해상' },
  { value: 'ISR210', label: '삼성화재' },
  { value: 'ISR212', label: '농협손보' },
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

/* ── 민원구분 ── */
const COMPLAINT_CATEGORY_OPTIONS = [
  { value: '', label: '전체' },
  { value: '대내', label: '대내' },
  { value: '대외', label: '대외' },
];

/* ── 민원유형 1차(대분류) — VOC는 3개만 ── */
const COMPLAINT_TYPE_MAJOR_OPTIONS = [
  { value: '', label: '전체' },
  { value: '불완전판매', label: '불완전판매' },
  { value: '보험업위반', label: '보험업위반' },
  { value: '기타', label: '기타' },
];

/* ── 민원유형 2차(소분류) ── */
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
    { value: '명함사용위반(사칭)', label: '명함사용위반(사칭)' },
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

/* ── 요청내용 ── */
const REQUEST_CONTENT_OPTIONS = [
  { value: '', label: '전체' },
  { value: '민원해지', label: '민원해지' },
  { value: '품보해지', label: '품보해지' },
  { value: '조사요청', label: '조사요청' },
  { value: '청약철회', label: '청약철회' },
  { value: '단순VOC', label: '단순VOC' },
  { value: '기타', label: '기타' },
];

/* ── 탭1: 민원현황 컬럼 (txt 기준) ── */
const complaintColumns = [
  { key: 'receptionDate', label: '접수일', width: 100 },
  { key: 'complaintCategory', label: '민원구분', width: 80 },
  {
    key: 'complaintTypeGroup',
    label: '민원유형',
    children: [
      { key: 'complaintTypeMajor', label: '대분류', width: 110 },
      { key: 'complaintTypeMinor', label: '소분류', width: 110 },
      { key: 'complaintTypeDetail', label: '상세사유', width: 130 },
    ],
  },
  { key: 'complainant', label: '민원인', width: 80 },
  { key: 'requestContent', label: '요청내용', width: 100 },
  {
    key: 'relatedEmployeeGroup',
    label: '관련임직원',
    children: [
      { key: 'relatedBuName', label: '사업단명', width: 90 },
      { key: 'relatedHqName', label: '본부명', width: 90 },
      { key: 'relatedBranchName', label: '지점명', width: 90 },
      { key: 'relatedEmployeeCode', label: '사원코드', width: 90 },
      { key: 'relatedEmployeeName', label: '사원명', width: 80 },
    ],
  },
  { key: 'processingResult', label: '처리결과', width: 80 },
  { key: 'closingDate', label: '종결일자', width: 100 },
  {
    key: 'contractInfoGroup',
    label: '계약정보',
    children: [
      { key: 'insuranceCompanyName', label: '보험사', width: 90 },
      { key: 'policyNumber', label: '증권번호', width: 130 },
      { key: 'insuranceType', label: '보종', width: 80 },
      { key: 'premium', label: '보험료', width: 90, align: 'right' as const },
      { key: 'installment', label: '회차', width: 60 },
      { key: 'contractorName', label: '계약자', width: 80 },
      { key: 'contractDate', label: '계약일자', width: 100 },
      { key: 'contractStatus', label: '계약상태', width: 80 },
      { key: 'productName', label: '상품명', width: 150 },
      { key: 'recruitAgent', label: '모집인', width: 80 },
      { key: 'collectionAgent', label: '수금인', width: 80 },
    ],
  },
];

/* ── 탭2: 비매칭 조회 컬럼 (txt 기준) ── */
const unmatchedColumns = [
  { key: 'unmatchedReason', label: '비매칭사유', width: 120 },
  { key: 'receptionDate', label: '접수일', width: 100 },
  { key: 'complaintCategory', label: '민원구분', width: 80 },
  {
    key: 'complaintTypeGroup',
    label: '민원유형',
    children: [
      { key: 'complaintTypeMajor', label: '대분류', width: 110 },
      { key: 'complaintTypeMinor', label: '소분류', width: 110 },
      { key: 'complaintTypeDetail', label: '상세사유', width: 130 },
    ],
  },
  { key: 'complainant', label: '민원인', width: 80 },
  { key: 'requestContent', label: '요청내용', width: 100 },
  {
    key: 'relatedEmployeeGroup',
    label: '관련임직원',
    children: [
      { key: 'relatedBuName', label: '사업단명', width: 90 },
      { key: 'relatedHqName', label: '본부명', width: 90 },
      { key: 'relatedBranchName', label: '지점명', width: 90 },
      { key: 'relatedEmployeeCode', label: '사원코드', width: 90 },
      { key: 'relatedEmployeeName', label: '사원명', width: 80 },
    ],
  },
  { key: 'processingResult', label: '처리결과', width: 80 },
  { key: 'closingDate', label: '종결일자', width: 100 },
  {
    key: 'contractInfoGroup',
    label: '계약정보',
    children: [
      { key: 'insuranceCompanyName', label: '보험사', width: 90 },
      { key: 'policyNumber', label: '증권번호', width: 130 },
      { key: 'insuranceType', label: '보종', width: 80 },
      { key: 'premium', label: '보험료', width: 90, align: 'right' as const },
      { key: 'installment', label: '회차', width: 60 },
      { key: 'contractorName', label: '계약자', width: 80 },
      { key: 'contractDate', label: '계약일자', width: 100 },
      { key: 'contractStatus', label: '계약상태', width: 80 },
      { key: 'productName', label: '상품명', width: 150 },
      { key: 'recruitAgent', label: '모집인', width: 80 },
      { key: 'collectionAgent', label: '수금인', width: 80 },
    ],
  },
];

type TabType = 'complaint' | 'unmatched';

export default function InsuranceVoc() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-06-30');
  const [receptionCode, setReceptionCode] = useState('');
  const [processingResult, setProcessingResult] = useState('');
  const [complaintCategory, setComplaintCategory] = useState('');
  const [complaintTypeMajor, setComplaintTypeMajor] = useState('');
  const [complaintTypeMinor, setComplaintTypeMinor] = useState('');
  const [requestContent, setRequestContent] = useState('');
  const [activeTab, setActiveTab] = useState<TabType>('complaint');

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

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
        const res = await complianceApi.getInsuranceCompanyComplaints({
          storeCode: getStoreCode(orgValues),
          receptionCode: receptionCode || undefined,
          processingResult: processingResult || undefined,
          complaintCategory: complaintCategory || undefined,
          complaintTypeMajor: complaintTypeMajor || undefined,
          complaintTypeMinor: complaintTypeMinor || undefined,
          requestContent: requestContent || undefined,
          startDate: startDate || undefined,
          endDate: endDate || undefined,
          unmatchedOnly: activeTab === 'unmatched' ? 'true' : undefined,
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
    [orgValues, startDate, endDate, receptionCode, processingResult,
     complaintCategory, complaintTypeMajor, complaintTypeMinor, requestContent, activeTab, page],
  );

  const handleSearch = () => {
    setPage(0);
    fetchData(0);
  };

  const handleTabChange = (tab: TabType) => {
    setActiveTab(tab);
    setPage(0);
  };

  /* 접수일자 프리셋 */
  const setDatePreset = (preset: string) => {
    const now = new Date();
    const y = now.getFullYear();
    const m = now.getMonth();
    switch (preset) {
      case '당월':
        setStartDate(`${y}-${String(m + 1).padStart(2, '0')}-01`);
        setEndDate(`${y}-${String(m + 1).padStart(2, '0')}-${new Date(y, m + 1, 0).getDate()}`);
        break;
      case '당분기': {
        const qStart = Math.floor(m / 3) * 3;
        setStartDate(`${y}-${String(qStart + 1).padStart(2, '0')}-01`);
        setEndDate(`${y}-${String(qStart + 3).padStart(2, '0')}-${new Date(y, qStart + 3, 0).getDate()}`);
        break;
      }
      case '전반기':
        setStartDate(`${y}-01-01`);
        setEndDate(`${y}-06-30`);
        break;
      case '전체':
        setStartDate('2000-01-01');
        setEndDate('9999-12-31');
        break;
    }
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="접수처" options={RECEPTION_OPTIONS} value={receptionCode} onChange={setReceptionCode} />
          <SelectFilter label="처리결과" options={PROCESSING_RESULT_OPTIONS} value={processingResult} onChange={setProcessingResult} />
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
        </FilterRow>
        <FilterRow>
          <SelectFilter label="민원구분" options={COMPLAINT_CATEGORY_OPTIONS} value={complaintCategory} onChange={setComplaintCategory} />
          <SelectFilter label="민원유형" options={COMPLAINT_TYPE_MAJOR_OPTIONS} value={complaintTypeMajor} onChange={handleMajorChange} />
          <SelectFilter label="" options={minorOptions} value={complaintTypeMinor} onChange={setComplaintTypeMinor} />
          <SelectFilter label="요청내용" options={REQUEST_CONTENT_OPTIONS} value={requestContent} onChange={setRequestContent} />
        </FilterRow>
      </FilterArea>

      <div className="toggle-tabs">
        <button className={`btn btn-sm ${activeTab === 'complaint' ? 'btn-primary' : 'btn-outline-secondary'}`} onClick={() => handleTabChange('complaint')}>
          민원현황
        </button>
        <button className={`btn btn-sm ${activeTab === 'unmatched' ? 'btn-primary' : 'btn-outline-secondary'}`} onClick={() => handleTabChange('unmatched')}>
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
