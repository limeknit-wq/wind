import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, MonthFilter, InsurerFilter, SelectFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

/* ── 진행상태 ── */
const PROGRESS_STATUS_OPTIONS = [
  { value: '', label: '본사승인제외' },
  { value: '전체', label: '전체' },
  { value: '지점처리', label: '지점처리' },
  { value: '사업단처리', label: '사업단처리' },
  { value: '본사검토', label: '본사검토' },
  { value: '본사승인', label: '본사승인' },
  { value: '반려', label: '반려' },
];

/* ── 등록여부 (관심계약 / 인사유의자) ── */
const REGISTRATION_OPTIONS = [
  { value: '', label: '전체' },
  { value: '등록', label: '등록' },
  { value: '미등록', label: '미등록' },
];

/* ── 사유서 ── */
const REASON_DOC_OPTIONS = [
  { value: '', label: '전체' },
  { value: '제출', label: '제출' },
  { value: '미제출', label: '미제출' },
];

/* ── 사업단 자기계약 / 패널티 ── */
const YN_OPTIONS = [
  { value: '', label: '전체' },
  { value: '해당', label: '해당' },
  { value: '미해당', label: '미해당' },
];

/* ── 그리드 컬럼 (txt 기준) ── */
const columns = [
  { key: 'progressStatus', label: '진행상태', width: 80 },
  { key: 'reasonDocUpload', label: '사유서업로드', width: 90 },
  { key: 'rmsGrade', label: 'RMS등급', width: 70 },
  { key: 'prevPrevMonthHighLapse', label: '전전월고액미유건여부', width: 130 },
  { key: 'prevMonthHighLapse', label: '직전월고액미유건여부', width: 130 },
  {
    key: 'relatedEmployeeGroup',
    label: '관련사원',
    children: [
      { key: 'relatedBuName', label: '사업단', width: 90 },
      { key: 'relatedBranchName', label: '지점', width: 90 },
      { key: 'relatedEmployeeCode', label: '사원코드', width: 90 },
      { key: 'relatedEmployeeName', label: '사원명', width: 80 },
      { key: 'joinDate', label: '입사일', width: 100 },
      { key: 'resignDate', label: '퇴사일', width: 100 },
    ],
  },
  {
    key: 'contractInfoGroup',
    label: '계약정보',
    children: [
      { key: 'insuranceCompanyName', label: '보험사', width: 90 },
      { key: 'policyNumber', label: '증권번호', width: 130 },
      { key: 'insuranceTypeCategory', label: '생손보구분', width: 80 },
      { key: 'subCategory', label: '중분류', width: 80 },
      { key: 'premium', label: '보험료', width: 90, align: 'right' as const },
      { key: 'installment', label: '회차', width: 60 },
      { key: 'contractorName', label: '계약자', width: 80 },
      { key: 'insuredName', label: '피보험자', width: 80 },
      { key: 'lastPaymentMonth', label: '최종납입월', width: 90 },
      { key: 'contractStatus', label: '계약상태', width: 80 },
      { key: 'collectionStatus', label: '수금상태', width: 80 },
      { key: 'contractDate', label: '계약일', width: 100 },
      { key: 'expirationMonth', label: '소멸월', width: 80 },
      { key: 'paymentCycle', label: '납입주기', width: 80 },
      { key: 'productName', label: '상품명', width: 150 },
      { key: 'recruitAgent', label: '모집인', width: 80 },
      { key: 'collectionAgent', label: '수금인', width: 80 },
    ],
  },
  {
    key: 'monitoringGroup',
    label: '집중모니터링선정여부',
    children: [
      { key: 'interestContract', label: '관심계약', width: 80 },
      { key: 'hrCautionPerson', label: '인사유의자', width: 80 },
    ],
  },
  {
    key: 'selfContractGroup',
    label: '사업단자기계약',
    children: [
      { key: 'autoExtractionResult', label: '자동추출결과', width: 100 },
      { key: 'selfContractYn', label: '자기계약여부', width: 90 },
      { key: 'penalty', label: '패널티', width: 70 },
    ],
  },
];

export default function HighAmountLapse() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [baseMonth, setBaseMonth] = useState('2026-03');
  const [expirationStartMonth, setExpirationStartMonth] = useState('2022-01');
  const [expirationEndMonth, setExpirationEndMonth] = useState('2022-06');
  const [progressStatus, setProgressStatus] = useState('');
  const [relatedEmployee, setRelatedEmployee] = useState('');
  const [interestContractReg, setInterestContractReg] = useState('');
  const [hrCautionReg, setHrCautionReg] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [reasonDoc, setReasonDoc] = useState('');
  const [selfContract, setSelfContract] = useState('');
  const [penaltyFilter, setPenaltyFilter] = useState('');

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  /* 소멸월 프리셋 */
  const setExpirationPreset = (preset: string) => {
    const now = new Date();
    const y = now.getFullYear();
    const m = now.getMonth(); // 0-based
    const fmt = (yr: number, mo: number) => `${yr}-${String(mo).padStart(2, '0')}`;
    switch (preset) {
      case '당월':
        setExpirationStartMonth(fmt(y, m + 1));
        setExpirationEndMonth(fmt(y, m + 1));
        break;
      case '전월': {
        const pm = m === 0 ? 12 : m;
        const py = m === 0 ? y - 1 : y;
        setExpirationStartMonth(fmt(py, pm));
        setExpirationEndMonth(fmt(py, pm));
        break;
      }
      case '전전월': {
        const pm2 = m <= 1 ? m + 11 : m - 1;
        const py2 = m <= 1 ? y - 1 : y;
        setExpirationStartMonth(fmt(py2, pm2));
        setExpirationEndMonth(fmt(py2, pm2));
        break;
      }
    }
  };

  const fetchData = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getHighAmountLapse({
          storeCode: getStoreCode(orgValues),
          baseMonth: baseMonth ? baseMonth.replace('-', '') : undefined,
          expirationStartMonth: expirationStartMonth ? expirationStartMonth.replace('-', '') : undefined,
          expirationEndMonth: expirationEndMonth ? expirationEndMonth.replace('-', '') : undefined,
          progressStatus: progressStatus || undefined,
          employeeCode: relatedEmployee || undefined,
          interestContractReg: interestContractReg || undefined,
          hrCautionReg: hrCautionReg || undefined,
          insurerType: insurerType || undefined,
          insuranceCompanyCode: insurerCode || undefined,
          policyNumber: policyNumber || undefined,
          reasonDoc: reasonDoc || undefined,
          selfContract: selfContract || undefined,
          penalty: penaltyFilter || undefined,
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
    [orgValues, baseMonth, expirationStartMonth, expirationEndMonth, progressStatus, relatedEmployee,
     interestContractReg, hrCautionReg, insurerType, insurerCode, policyNumber, reasonDoc, selfContract, penaltyFilter, page],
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
          <MonthFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} />
          <SelectFilter label="진행상태" options={PROGRESS_STATUS_OPTIONS} value={progressStatus} onChange={setProgressStatus} />
          <span className="filter-label">소멸월조회</span>
          <input type="month" className="filter-input" value={expirationStartMonth} onChange={(e) => setExpirationStartMonth(e.target.value)} style={{ width: 130 }} />
          <span style={{ margin: '0 4px' }}>~</span>
          <input type="month" className="filter-input" value={expirationEndMonth} onChange={(e) => setExpirationEndMonth(e.target.value)} style={{ width: 130 }} />
          <div style={{ display: 'flex', gap: '2px', alignItems: 'center', marginLeft: 4 }}>
            {['당월', '전월', '전전월'].map((p) => (
              <button key={p} className="filter-preset-btn" onClick={() => setExpirationPreset(p)}
                style={{ padding: '2px 6px', fontSize: '11px', cursor: 'pointer' }}>{p}</button>
            ))}
          </div>
        </FilterRow>
        <FilterRow>
          <SearchInput value={relatedEmployee} onChange={setRelatedEmployee} placeholder="관련임직원" />
          <SelectFilter label="관심계약 등록여부" options={REGISTRATION_OPTIONS} value={interestContractReg} onChange={setInterestContractReg} />
          <SelectFilter label="인사유의자 등록여부" options={REGISTRATION_OPTIONS} value={hrCautionReg} onChange={setHrCautionReg} />
        </FilterRow>
        <FilterRow>
          <InsurerFilter typeValue={insurerType} companyValue={insurerCode} onTypeChange={setInsurerType} onCompanyChange={setInsurerCode} />
          <TextFilter label="증권번호" value={policyNumber} onChange={setPolicyNumber} placeholder="" />
          <SelectFilter label="사유서" options={REASON_DOC_OPTIONS} value={reasonDoc} onChange={setReasonDoc} />
          <SelectFilter label="사업단 자기계약" options={YN_OPTIONS} value={selfContract} onChange={setSelfContract} />
          <SelectFilter label="패널티" options={YN_OPTIONS} value={penaltyFilter} onChange={setPenaltyFilter} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={data}
        title="고액계약미유지"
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
