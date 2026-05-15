import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, RadioFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';
import { LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS } from '../../../../constants/options';

/* ── 불완전판매사유 ── */
const INCOMPLETE_REASON_OPTIONS = [
  { value: '', label: '전체' },
  { value: '상품설명위반', label: '상품설명위반' },
  { value: '자필미서명', label: '자필미서명' },
  { value: '서류미교부', label: '서류미교부' },
  { value: '민원해지', label: '민원해지' },
  { value: '무효', label: '무효' },
];

/* ── 매칭여부 ── */
const MATCHING_OPTIONS = [
  { value: '', label: '전체' },
  { value: '매칭', label: '매칭' },
  { value: '비매칭', label: '비매칭' },
];

/* ── 보험사 라디오 ── */
const INSURER_TYPE_OPTIONS = [
  { value: '', label: '전체' },
  { value: '생보', label: '생보' },
  { value: '손보', label: '손보' },
];

/* ── 그리드 컬럼 (txt 기준) ── */
const columns = [
  { key: 'processDate', label: '처리일자', width: 100 },
  { key: 'incompleteReason', label: '불완전판매사유', width: 120 },
  {
    key: 'relatedEmployeeGroup',
    label: '관련임직원',
    children: [
      { key: 'relatedBuName', label: '사업단명', width: 90 },
      { key: 'relatedHqName', label: '본부명', width: 90 },
      { key: 'relatedBranchName', label: '지점명', width: 90 },
      { key: 'relatedEmployeeCode', label: '사원코드', width: 90 },
      { key: 'relatedEmployeeName', label: '사원명', width: 80 },
      { key: 'relatedEmployeeBlank', label: '', width: 30 },
      { key: 'joinDate', label: '입사일', width: 100 },
      { key: 'resignDate', label: '퇴사일', width: 100 },
      { key: 'employmentType', label: '재직구분', width: 80 },
    ],
  },
  {
    key: 'contractInfoGroup',
    label: '계약정보',
    children: [
      { key: 'unmatchedReason', label: '비매칭사유', width: 100 },
      { key: 'confirmed', label: '확정', width: 60 },
      { key: 'insuranceCompanyName', label: '보험사', width: 90 },
      { key: 'policyNumber', label: '증권번호', width: 130 },
      { key: 'contractInfoBlank', label: '', width: 30 },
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
  { key: 'remarks', label: '비고', width: 150 },
];

export default function IncompleteSalesMgmt() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-06-30');
  const [relatedEmployee, setRelatedEmployee] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [incompleteReason, setIncompleteReason] = useState('');
  const [matchingYn, setMatchingYn] = useState('');

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  // 보험사 라디오에 따라 드롭다운 옵션 결정
  const insurerDropdownOptions = insurerType === '생보'
    ? LIFE_INSURANCE_OPTIONS
    : insurerType === '손보'
      ? NON_LIFE_INSURANCE_OPTIONS
      : [];

  const handleInsurerTypeChange = (v: string) => {
    setInsurerType(v);
    setInsurerCode('');
  };

  const fetchData = useCallback(
    async (fetchPage?: number) => {
      try {
        const res = await complianceApi.getImperfectSales({
          storeCode: getStoreCode(orgValues),
          startDate: startDate || undefined,
          endDate: endDate || undefined,
          employeeCode: relatedEmployee || undefined,
          insurerType: insurerType || undefined,
          insuranceCompanyCode: insurerCode || undefined,
          policyNumber: policyNumber || undefined,
          incompleteReason: incompleteReason || undefined,
          matchingYn: matchingYn || undefined,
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
    [orgValues, startDate, endDate, relatedEmployee, insurerType, insurerCode, policyNumber, incompleteReason, matchingYn, page],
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
          <DateRangeFilter
            label="처리일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <SearchInput value={relatedEmployee} onChange={setRelatedEmployee} placeholder="관련임직원" />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="보험사" options={INSURER_TYPE_OPTIONS} value={insurerType} onChange={handleInsurerTypeChange} />
          {insurerDropdownOptions.length > 0 && (
            <SelectFilter label="" options={insurerDropdownOptions} value={insurerCode} onChange={setInsurerCode} />
          )}
          <TextFilter label="증권번호" value={policyNumber} onChange={setPolicyNumber} placeholder="" />
          <SelectFilter label="불완전판매사유" options={INCOMPLETE_REASON_OPTIONS} value={incompleteReason} onChange={setIncompleteReason} />
          <SelectFilter label="매칭여부" options={MATCHING_OPTIONS} value={matchingYn} onChange={setMatchingYn} />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        title="업로드건수"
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
