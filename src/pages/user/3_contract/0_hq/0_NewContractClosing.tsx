import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import {
  OrgFilter,
  getStoreCode,
  getMonthRange,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  TextFilter,
  SearchInput,
} from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import {
  LIFE_INSURANCE_OPTIONS,
  NON_LIFE_INSURANCE_OPTIONS,
  CONTRACT_STATUS_OPTIONS,
} from '../../../../constants/options';

const SUB_TABS = ['신계약'] as const;

/* ── 상세 테이블 컬럼 (메가넷 테이블 순서) ── */
const detailColumns = [
  { key: 'no', label: 'NO', width: 50 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 100 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 80 },
  { key: 'recruitEmployeeCode', label: '모집사원코드', width: 100 },
  { key: 'recruitEmployeeName', label: '모집사원명', width: 80 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'insurerType', label: '생손보구분', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'insuredName', label: '피보험자', width: 80 },
  { key: 'monthlyPremium', label: '월납화보험료', width: 100 },
  { key: 'actualPremium', label: '보험료', width: 100 },
  { key: 'convertedP1stYear', label: '환산보험료', width: 100 },
  { key: 'totalConvertedPremium', label: '조정환산액', width: 100 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractDetailStatus', label: '계약상세', width: 80 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'paymentCycle', label: '납입방법', width: 80 },
  { key: 'lastPaymentInstallment', label: '납입회차', width: 80 },
  { key: 'lastPaymentDate', label: '최종납일', width: 90 },
  { key: 'lastPaymentMonth', label: '최종월도', width: 80 },
  { key: 'productName', label: '상품명', width: 200 },
  { key: 'productGroup', label: '상품종류', width: 80 },
  { key: 'maturityDate', label: '보험만기', width: 90 },
  { key: 'insurancePeriod', label: '납입기간', width: 80 },
  { key: 'statusChangeDate', label: '상태변경일', width: 90 },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'headquartersName', label: '본부', width: 100 },
  { key: 'subBranchName', label: '지점', width: 100 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
  {
    key: 'currentCollection', label: '현재수금',
    children: [
      { key: 'insurerCollectionAgentCode', label: '사용인코드', width: 100 },
    ],
  },
  {
    key: 'firstUpload', label: '메가넷계약 최초업로드사용인',
    children: [
      { key: 'firstUploadAgentCode', label: '사용인코드', width: 100 },
      { key: 'firstUploadEmployeeCode', label: '사원코드', width: 90 },
      { key: 'firstUploadEmployeeName', label: '사원명', width: 80 },
    ],
  },
  { key: 'remarks', label: '비고', width: 100 },
  { key: 'dbContractYn', label: 'DB계약여부', width: 90 },
  { key: 'collectionMethod', label: '수금방법', width: 80 },
  { key: 'transferDate', label: '이체일', width: 80 },
  { key: 'contractorBirthDate', label: '생년월일', width: 90 },
  { key: 'elapsedInstallment', label: '경과회차', width: 80 },
  { key: 'associationBranchNumber', label: '협회번호', width: 90 },
  { key: 'associationReportName', label: '협회지점명', width: 120 },
];

const SUM_FIELDS = ['monthlyPremium', 'actualPremium', 'convertedP1stYear', 'totalConvertedPremium'];

/** 보험사코드 → 생보/손보 구분 */
function getInsurerType(code?: string): string {
  if (!code) return '';
  if (code.startsWith('ISR1')) return '생보';
  if (code.startsWith('ISR2')) return '손보';
  return '';
}

export default function NewContractClosing() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);

  // Row 1: 조직
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);

  // Row 2: 관리구분 (비활성화 — 신계약마스터에 수금사원코드 없음), 모집사원, 수금사원
  const [managementType] = useState('recruit');
  const [recruitEmployee, setRecruitEmployee] = useState('');
  const [recruitEmployeeName, setRecruitEmployeeName] = useState('');
  const [collectionEmployee, setCollectionEmployee] = useState('');
  const [collectionEmployeeName, setCollectionEmployeeName] = useState('');
  const [recruitDialogOpen, setRecruitDialogOpen] = useState(false);
  const [collectionDialogOpen, setCollectionDialogOpen] = useState(false);

  // Row 3: 보험사, 계약일자
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [startDate, setStartDate] = useState(() => getMonthRange(0).start);
  const [endDate, setEndDate] = useState(() => getMonthRange(0).end);

  // 보험사 라디오에 따라 드롭다운 옵션 필터 (전체 선택 시 생보+손보 모두 표시)
  const insuranceDropdownOptions = useMemo(() => {
    if (insuranceType === 'life') return [{ label: '-전체-', value: '' }, ...LIFE_INSURANCE_OPTIONS];
    if (insuranceType === 'nonlife') return [{ label: '-전체-', value: '' }, ...NON_LIFE_INSURANCE_OPTIONS];
    return [{ label: '-전체-', value: '' }, ...LIFE_INSURANCE_OPTIONS, ...NON_LIFE_INSURANCE_OPTIONS];
  }, [insuranceType]);

  // Row 4: 계약구분, 계약상태, 마감구분
  const [contractType, setContractType] = useState('all');
  const [contractStatus, setContractStatus] = useState('');
  const [closingType, setClosingType] = useState('settlement');

  // Row 5: 증권번호, 계약자, 피보험자
  const [policyNumber, setPolicyNumber] = useState('');
  const [contractorName, setContractorName] = useState('');
  const [insuredName, setInsuredName] = useState('');

  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getNewContractClosing({
      insuranceTypeCode: insuranceType === 'all' ? undefined : insuranceType,
      insuranceCompanyCode: insuranceCompany || undefined,
      contractType: contractType === 'all' ? undefined : contractType,
      contractStatus: contractStatus || undefined,
      closingType: closingType === 'settlement' ? '정산' : closingType || undefined,
      contractDateFrom: startDate || undefined,
      contractDateTo: endDate || undefined,
      policyNumber: policyNumber || undefined,
      contractorName: contractorName || undefined,
      insuredName: insuredName || undefined,
      recruitEmployeeCode: recruitEmployee || undefined,
      collectionEmployeeCode: collectionEmployee || undefined,
      storeCode: getStoreCode(orgValues),
      size: 100000,
    }).then((res) => {
      setData((res.data?.content ?? []).map((item: any, idx: number) => ({
        ...item,
        no: idx + 1,
        // 수금사원코드/명 = 모집사원코드/명 (신계약마스터에 수금사원코드 없음)
        collectionEmployeeCode: item.recruitEmployeeCode,
        collectionEmployeeName: item.recruitEmployeeName,
        // 생손보구분: 보험사코드 기준
        insurerType: getInsurerType(item.insuranceCompanyCode),
      })));
      setTotalCount(res.data?.totalElements ?? 0);
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  // 상세 테이블 footer 합계
  const computedFooter = useMemo(() => {
    const footer: Record<string, any> = { collectionEmployeeCode: '합계' };
    // leaf columns from detailColumns
    const leafKeys: string[] = [];
    detailColumns.forEach((col) => {
      if ('children' in col && col.children) {
        col.children.forEach((c) => leafKeys.push(c.key));
      } else {
        leafKeys.push(col.key);
      }
    });
    leafKeys.forEach((key) => {
      if (SUM_FIELDS.includes(key)) {
        footer[key] = data
          .reduce((sum, row) => sum + (Number(row[key]) || 0), 0)
          .toLocaleString();
      } else {
        footer[key] = '';
      }
    });
    return footer;
  }, [data]);

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        showReset
        extraButtons={
          <>
            <button type="button" className="btn btn-outline-primary">정산업로드현황</button>
            <button type="button" className="btn btn-outline-secondary">CSV</button>
          </>
        }
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <RadioFilter
            label="관리구분"
            name="managementType"
            value={managementType}
            onChange={() => {}}
            options={[
              { label: '모집사원', value: 'recruit' },
              { label: '수금사원', value: 'collection' },
            ]}
            disabled
          />
          <span className="filter-label">모집사원</span>
          <SearchInput
            value={recruitEmployee ? `${recruitEmployee} ${recruitEmployeeName}` : ''}
            onChange={(v) => { setRecruitEmployee(v); setRecruitEmployeeName(''); }}
            onSearch={() => setRecruitDialogOpen(true)}
            placeholder="모집사원"
          />
          <span className="filter-label">수금사원</span>
          <SearchInput
            value={collectionEmployee ? `${collectionEmployee} ${collectionEmployeeName}` : ''}
            onChange={(v) => { setCollectionEmployee(v); setCollectionEmployeeName(''); }}
            onSearch={() => setCollectionDialogOpen(true)}
            placeholder="수금사원"
            disabled
          />
        </FilterRow>
        <FilterRow>
          <RadioFilter
            label="보험사"
            name="insuranceType"
            value={insuranceType}
            onChange={setInsuranceType}
            options={[
              { label: '전체', value: 'all' },
              { label: '생보', value: 'life' },
              { label: '손보', value: 'nonlife' },
            ]}
          />
          <SelectFilter
            label=""
            value={insuranceCompany}
            onChange={setInsuranceCompany}
            options={insuranceDropdownOptions}
          />
          <DateRangeFilter
            label="계약일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
        </FilterRow>
        <FilterRow>
          <RadioFilter
            label="계약구분"
            name="contractType"
            value={contractType}
            onChange={setContractType}
            options={[
              { label: '전체', value: 'all' },
              { label: '장기', value: '장기' },
              { label: '일반', value: '일반' },
            ]}
          />
          <SelectFilter
            label="계약상태"
            value={contractStatus}
            onChange={setContractStatus}
            options={CONTRACT_STATUS_OPTIONS}
          />
          <RadioFilter
            label="마감구분"
            name="closingType"
            value={closingType}
            onChange={setClosingType}
            options={[
              { label: '정산(마감)', value: 'settlement' },
            ]}
          />
        </FilterRow>
        <FilterRow>
          <TextFilter
            label="증권번호"
            value={policyNumber}
            onChange={setPolicyNumber}
          />
          <TextFilter
            label="계약자"
            value={contractorName}
            onChange={setContractorName}
          />
          <TextFilter
            label="피보험자"
            value={insuredName}
            onChange={setInsuredName}
          />
        </FilterRow>
      </FilterArea>

      <div className="mt-3">
        <div className="sub-tabs">
          {SUB_TABS.map((tab) => (
            <button
              key={tab}
              type="button"
              className={`sub-tab${activeSubTab === tab ? ' active' : ''}`}
              onClick={() => setActiveSubTab(tab)}
            >
              {tab}
            </button>
          ))}
        </div>
      </div>

      <div className="info-text">
        ※ "환납화보험료"란, 보험료 납입방법 (월납, 2개월납, 6개월납, 연납, 일시납) 보험료를 월단위로 환산한 보험료를 의미합니다.
      </div>

      {/* 상세 계약 리스트 */}
      <DataTable
        columns={detailColumns}
        data={data}
        footerData={computedFooter}
        totalCount={totalCount}
        title="신계약 마감조회(전월)"
      />

      {/* 모집사원 검색 다이얼로그 */}
      <EmployeeSearchDialog
        open={recruitDialogOpen}
        onClose={() => setRecruitDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setRecruitEmployee(emp.employeeCode);
          setRecruitEmployeeName(emp.employeeName);
        }}
        title="모집사원 선택"
      />

      {/* 수금사원 검색 다이얼로그 */}
      <EmployeeSearchDialog
        open={collectionDialogOpen}
        onClose={() => setCollectionDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setCollectionEmployee(emp.employeeCode);
          setCollectionEmployeeName(emp.employeeName);
        }}
        title="수금사원 선택"
      />
    </div>
  );
}
