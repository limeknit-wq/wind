import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, TextFilter, DateRangeFilter, MonthFilter, SearchInput, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const SUB_TABS = ['심사신청', '가입현황', '보증청구'] as const;

/* ── 탭별 컬럼 정의 ── */

const applicationColumns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 90 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 60 },
  { key: 'birthDate', label: '생년월일', width: 80 },
  { key: '_detail', label: '상세', width: 50, align: 'center' as const },
  { key: 'enrollmentMethod', label: '가입방식', width: 90 },
  { key: 'amount', label: '가입금액(천)', width: 100, align: 'right' as const },
  { key: 'category', label: '구분', width: 60 },
  { key: 'applicationDate', label: '청약일', width: 80 },
  { key: 'consentYn', label: '신용조회동의여부', width: 110, align: 'center' as const },
  { key: 'enrollmentPossible', label: '가입가능여부', width: 90, align: 'center' as const },
  { key: 'reason', label: '사유', width: 80 },
  { key: 'enrollmentLimitAmount', label: '가입한도금액(천)', width: 110, align: 'right' as const },
  { key: 'guaranteeAmount', label: '유효보증금액(천)', width: 110, align: 'right' as const },
  { key: 'availableAmount', label: '가능금액(천)', width: 100, align: 'right' as const },
  { key: 'premium', label: '보험료(원)', width: 90, align: 'right' as const },
  { key: 'reviewStatus', label: '심사상태', width: 70 },
  { key: '_enrollmentComplete', label: '가입완료처리', width: 90, align: 'center' as const },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'phoneNumber', label: '전화번호', width: 110 },
  { key: 'remarks', label: '비고', width: 120 },
];

const enrollmentColumns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'insuranceContractStatus', label: '계약상태', width: 70 },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 90 },
  { key: 'centerName', label: '센터', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
  { key: 'employeeCode', label: '사원번호', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 60 },
  { key: 'employmentType', label: '재직상태', width: 70 },
  { key: 'birthDate', label: '생년월일', width: 80 },
  { key: 'enrollmentMethod', label: '가입방식', width: 90 },
  { key: 'amount', label: '가입금액(천)', width: 100, align: 'right' as const },
  { key: 'approvedAmount', label: '인정금액(천)', width: 100, align: 'right' as const },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractStartDate', label: '계약시작일', width: 90 },
  { key: 'contractEndDate', label: '계약종료일', width: 90 },
  { key: 'renewalDate', label: '갱신일', width: 80 },
  { key: 'insuranceStartDate', label: '보험시작일', width: 90 },
  { key: 'insuranceEndDate', label: '보험종료일', width: 90 },
  { key: 'increaseDate', label: '증액일자', width: 80 },
  { key: 'increaseAmount', label: '증액금액', width: 80, align: 'right' as const },
  { key: 'decreaseDate', label: '감액일자', width: 80 },
  { key: 'decreaseAmount', label: '감액금액', width: 80, align: 'right' as const },
  { key: 'accumulationRate', label: '적립금(한도)', width: 90, align: 'right' as const },
  { key: 'attachmentFileName', label: '파일첨부', width: 80 },
  { key: 'remarks', label: '비고', width: 120 },
  { key: 'guaranteeInsuranceClaimYn', label: '청구여부', width: 70, align: 'center' as const },
  { key: 'guaranteeInsuranceClaimDate', label: '최종청구일', width: 90 },
  { key: 'guaranteeInsuranceStartMonth', label: '최초발생년월', width: 100 },
  { key: 'guaranteeInsuranceEndMonth', label: '최종년월', width: 80 },
  { key: 'guaranteeInsuranceUnrecoveredAmount', label: '미환수금액', width: 90, align: 'right' as const },
];

const claimColumns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'guaranteeInsuranceClaimDate', label: '청구일자', width: 90 },
  { key: 'headquartersName', label: '본부명', width: 90 },
  { key: 'branchName', label: '지점명', width: 90 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'employmentType', label: '재직상태', width: 70 },
  { key: 'rankCode', label: '직급', width: 60 },
  { key: 'birthDate', label: '생년월일', width: 80 },
  { key: 'enrollmentMethod', label: '가입방식', width: 90 },
  { key: 'amount', label: '가입금액', width: 90, align: 'right' as const },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractStartDate', label: '계약시작일', width: 90 },
  { key: 'contractEndDate', label: '계약종료일', width: 90 },
  { key: 'insuranceStartDate', label: '보험시작일', width: 90 },
  { key: 'insuranceEndDate', label: '보험종료일', width: 90 },
  { key: 'guaranteeInsuranceStartMonth', label: '최초발생년월', width: 100 },
  { key: 'guaranteeInsuranceUnrecoveredAmount', label: '미환수금액', width: 90, align: 'right' as const },
  { key: 'guaranteeInsuranceClaimAmount', label: '청구금액', width: 90, align: 'right' as const },
  { key: 'guaranteeInsurancePaymentAmount', label: '지급금액', width: 90, align: 'right' as const },
  { key: 'guaranteeInsuranceCompletionDate', label: '보상완료일', width: 90 },
  { key: 'remarks', label: '비고', width: 120 },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터 옵션 ── */
const CONTRACT_STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '유효', value: '01' },
  { label: '만료', value: '02' },
  { label: '해지', value: '03' },
];

const REVIEW_STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '진행중', value: 'S02' },
  { label: '심사완료', value: 'S03' },
];

const ENROLLMENT_METHOD_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '보증보험', value: 'A' },
  { label: '보증지원(정착)', value: 'K' },
];

export default function SeoulGuarantee() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [contractStatus, setContractStatus] = useState('');
  const [enrollmentMethod, setEnrollmentMethod] = useState('');
  const [reviewStatus, setReviewStatus] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [renewalTarget, setRenewalTarget] = useState('');
  const [useRenewalTarget, setUseRenewalTarget] = useState(false);
  const [billBaseMonth, setBillBaseMonth] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const getTabIndex = () => {
    switch (activeSubTab) {
      case '심사신청': return '0';
      case '가입현황': return '1';
      case '보증청구': return '2';
      default: return '0';
    }
  };

  const fetchData = () => {
    hrApi.getGuarantees({
      storeCode: getStoreCode(orgValues),
      tabIndex: getTabIndex(),
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      contractStatus: contractStatus || undefined,
      enrollmentMethod: enrollmentMethod || undefined,
      status: reviewStatus || undefined,
      employeeName: employeeName || undefined,
      renewalTarget: useRenewalTarget && renewalTarget ? renewalTarget.replace(/-/g, '') : undefined,
      billBaseMonth: billBaseMonth ? billBaseMonth.replace(/-/g, '') : undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = result.content ?? result;
      setData(Array.isArray(list) ? list : []);
      setTotalCount(result.totalElements ?? (Array.isArray(list) ? list.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  // 탭별 데이터/컬럼 선택
  const getTabColumns = () => {
    switch (activeSubTab) {
      case '심사신청': return applicationColumns;
      case '가입현황': return enrollmentColumns;
      case '보증청구': return claimColumns;
      default: return applicationColumns;
    }
  };

  const getTabTitle = () => {
    switch (activeSubTab) {
      case '심사신청': return '심사신청';
      case '가입현황': return '가입현황';
      case '보증청구': return '보증청구';
      default: return '심사신청';
    }
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="신청일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="계약상태" value={contractStatus} onChange={setContractStatus} options={CONTRACT_STATUS_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="심사상태" value={reviewStatus} onChange={setReviewStatus} options={REVIEW_STATUS_OPTIONS} />
          <SelectFilter label="가입방식" value={enrollmentMethod} onChange={setEnrollmentMethod} options={ENROLLMENT_METHOD_OPTIONS} />
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
        {(activeSubTab === '가입현황' || activeSubTab === '보증청구') && (
          <FilterRow>
            <CheckboxFilter label="갱신대상" checked={useRenewalTarget} onChange={setUseRenewalTarget} text="사용" />
            {useRenewalTarget && (
              <MonthFilter label="" value={renewalTarget} onChange={setRenewalTarget} />
            )}
            {activeSubTab === '보증청구' && (
              <MonthFilter label="청구기준년월" value={billBaseMonth} onChange={setBillBaseMonth} />
            )}
          </FilterRow>
        )}
      </FilterArea>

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

      <div className="mt-1">
        <BasicTable
          columns={getTabColumns()}
          data={addRowNumbers(data)}
          title={getTabTitle()}
          totalCount={totalCount}
          scrollable
        />
      </div>

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
