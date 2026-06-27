import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, DateRangeFilter, MonthFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const SUB_TABS = ['가입신청', '증액대상자'] as const;

/* ── 탭별 컬럼 정의 ── */

/* 이행보증 가입신청 */
const applicationColumns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 90 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 60 },
  { key: 'employmentType', label: '재직상태', width: 70 },
  { key: 'birthDate', label: '생년월일', width: 80 },
  { key: 'guaranteeType', label: '보증종류', width: 90 },
  { key: 'requestAmount', label: '신청금액(천)', width: 100, align: 'right' as const },
  { key: 'currentGuaranteeAmount', label: '기존보증금액(천)', width: 120, align: 'right' as const },
  { key: 'consentYn', label: '신용조회동의여부', width: 110, align: 'center' as const },
  { key: 'enrollmentPossible', label: '가입가능여부', width: 90, align: 'center' as const },
  { key: 'reason', label: '사유', width: 90 },
  { key: 'premium', label: '보험료(원)', width: 90, align: 'right' as const },
  { key: 'applicationDate', label: '청약일', width: 80 },
  { key: 'reviewStatus', label: '심사상태', width: 70 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'phoneNumber', label: '전화번호', width: 110 },
  { key: 'remarks', label: '비고', width: 120 },
];

/* 증액대상자 확인 */
const increaseTargetColumns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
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
  { key: 'guaranteeType', label: '보증종류', width: 90 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'currentGuaranteeAmount', label: '현재보증금액(천)', width: 120, align: 'right' as const },
  { key: 'requiredGuaranteeAmount', label: '필요보증금액(천)', width: 120, align: 'right' as const },
  { key: 'shortfallAmount', label: '증액필요금액(천)', width: 120, align: 'right' as const },
  { key: 'increaseTargetReason', label: '증액사유', width: 120 },
  { key: 'insuranceEndDate', label: '보험종료일', width: 90 },
  { key: 'renewalDate', label: '갱신일', width: 80 },
  { key: 'baseMonth', label: '기준년월', width: 80 },
  { key: 'remarks', label: '비고', width: 120 },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터 옵션 ── */
const REVIEW_STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '신청', value: 'S01' },
  { label: '진행중', value: 'S02' },
  { label: '심사완료', value: 'S03' },
];

const EMPLOYMENT_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '재직', value: '1' },
  { label: '휴직', value: '2' },
  { label: '퇴직', value: '3' },
];

const GUARANTEE_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '이행보증', value: 'P' },
  { label: '정착지원금', value: 'K' },
  { label: '대여금', value: 'L' },
];

export default function PerformanceGuarantee() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [reviewStatus, setReviewStatus] = useState('');
  const [guaranteeType, setGuaranteeType] = useState('');
  const [employmentType, setEmploymentType] = useState('');
  const [baseMonth, setBaseMonth] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const getTabIndex = () => (activeSubTab === '가입신청' ? '0' : '1');

  const fetchData = () => {
    hrApi.getPerformanceGuarantees({
      storeCode: getStoreCode(orgValues),
      tabIndex: getTabIndex(),
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      status: reviewStatus || undefined,
      guaranteeType: guaranteeType || undefined,
      employmentType: employmentType || undefined,
      baseMonth: baseMonth ? baseMonth.replace(/-/g, '') : undefined,
      employeeName: employeeName || undefined,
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

  const getTabColumns = () =>
    activeSubTab === '가입신청' ? applicationColumns : increaseTargetColumns;

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="보증종류" value={guaranteeType} onChange={setGuaranteeType} options={GUARANTEE_TYPE_OPTIONS} />
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
        {activeSubTab === '가입신청' ? (
          <FilterRow>
            <DateRangeFilter label="신청일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
            <SelectFilter label="심사상태" value={reviewStatus} onChange={setReviewStatus} options={REVIEW_STATUS_OPTIONS} />
          </FilterRow>
        ) : (
          <FilterRow>
            <MonthFilter label="기준년월" value={baseMonth} onChange={setBaseMonth} />
            <SelectFilter label="재직상태" value={employmentType} onChange={setEmploymentType} options={EMPLOYMENT_TYPE_OPTIONS} />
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
          title={activeSubTab}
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
