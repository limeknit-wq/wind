import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput, TextFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const BU_STATUS_OPTIONS = [
  { label: '전체', value: '' },
  { label: '신청', value: '신청' },
  { label: '사업단승인', value: '사업단승인' },
  { label: '사업단반려', value: '사업단반려' },
];

const HQ_STATUS_OPTIONS = [
  { label: '전체', value: '' },
  { label: '본사승인', value: '본사승인' },
  { label: '본사반려', value: '본사반려' },
];

/** 직급코드 → 직급명 */
const RANK_MAP: Record<string, string> = {
  FC: 'FC', OM: 'OM', SM: 'SM', FM: 'FM', TM: 'TM', BM: 'BM',
  F01: 'FC', F02: 'OM', F03: 'SM', F04: 'FM', F05: 'TM', F06: 'BM',
};

/** 재직구분코드 → 한글명 */
const EMPLOYMENT_TYPE_MAP: Record<string, string> = {
  '001': '재직', '100': '후보자', '002': '퇴직', '003': '휴직',
  재직: '재직', 퇴직: '퇴직', 후보자: '후보자',
  F: '위촉', T: '해촉', Y: '해촉', N: '위촉',
};

const columns = [
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'g_basic', label: '후보자 기본정보', children: [
    { key: 'businessUnitName', label: '사업단', width: 100 },
    { key: 'headquartersName', label: '본부', width: 80 },
    { key: 'branchName', label: '지점', width: 80 },
    { key: 'centerName', label: '센터', width: 80 },
    { key: 'teamName', label: '팀', width: 80 },
    { key: 'name', label: '후보자명', width: 80 },
    { key: 'employeeCode', label: '사원코드', width: 80 },
    { key: 'residentNumber', label: '주민번호', width: 110 },
    { key: 'positionGradeCode', label: '직급', width: 60 },
  ]},
  { key: 'employmentType', label: '재직구분', width: 70 },
  { key: 'g_sign', label: '문자발송/전자서명', children: [
    { key: 'signSmsSent', label: '발송여부', width: 70 },
    { key: 'signSmsSentDate', label: '발송일시', width: 120 },
  ]},
  { key: 'g_doc', label: '위촉서류', children: [
    { key: 'appointDocConfirm', label: '확인', width: 60 },
    { key: 'appointDocCount', label: '건수', width: 50 },
  ]},
  { key: 'restrictionYn', label: '위촉제한', width: 60 },
  { key: 'restrictionTransfer', label: '이적횟수초과', width: 80 },
  { key: 'restrictionSanction', label: '제재이력', width: 60 },
  { key: 'restrictionFraud', label: '보험사기', width: 60 },
  { key: 'restrictionMisselling', label: '불완전판매', width: 70 },
  { key: 'restrictionClawback', label: '수당환수', width: 60 },
  { key: 'restrictionGuarantee', label: '보증보험', width: 60 },
  { key: 'restrictionEclean', label: '이클린미제공', width: 80 },
  { key: 'g_bu', label: '사업단 승인', children: [
    { key: 'buApprovalDate', label: '처리일자', width: 90 },
    { key: 'buProgressStatus', label: '승인결과', width: 80 },
    { key: 'buRejectReason', label: '미결사유', width: 100 },
  ]},
  { key: 'g_hq', label: '본사 승인', children: [
    { key: 'hqApprovalDate', label: '처리일자', width: 90 },
    { key: 'hqProgressStatus', label: '승인결과', width: 80 },
    { key: 'hqRejectReason', label: '미결사유', width: 100 },
  ]},
  { key: 'applicantName', label: '신청사원', width: 80 },
];

export default function CandidateRegister() {
  const [data, setData] = useState<any[]>([]);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [buStatus, setBuStatus] = useState('');
  const [hqStatus, setHqStatus] = useState('');
  const [searchCode, setSearchCode] = useState('');
  const [searchName, setSearchName] = useState('');
  const [excludeHqApproval, setExcludeHqApproval] = useState(false);

  const fetchData = (page = 0) => {
    hrApi.getCandidates({
      storeCode: getStoreCode(orgValues),
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      buProgressStatus: buStatus || undefined,
      hqProgressStatus: hqStatus || undefined,
      employeeCode: searchCode || undefined,
      employeeName: searchName || undefined,
      excludeHqApproval: excludeHqApproval ? 'Y' : undefined,
      page,
      size: 100,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      const mapped = (Array.isArray(items) ? items : []).map((row: any) => ({
        ...row,
        positionGradeCode: RANK_MAP[row.positionGradeCode] ?? row.positionGradeCode ?? '',
        employmentType: EMPLOYMENT_TYPE_MAP[row.employmentType] ?? row.employmentType ?? '',
        signSmsSentDate: row.signSmsSentDate ? String(row.signSmsSentDate).slice(0, 19) : '',
      }));
      setData(mapped);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
      setTotalPages(result.totalPages ?? 1);
      setCurrentPage(page);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={() => fetchData(0)} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="신청일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="승인상태" value={buStatus} onChange={setBuStatus} options={BU_STATUS_OPTIONS} width={110} />
          <SelectFilter label="" value={hqStatus} onChange={setHqStatus} options={HQ_STATUS_OPTIONS} width={100} />
          <CheckboxFilter label="" checked={excludeHqApproval} onChange={setExcludeHqApproval} text="본사승인제외" />
          <span className="filter-label">사원</span>
          <SearchInput value={searchCode} onChange={setSearchCode} placeholder="사번/성명" onSearch={() => setEmployeeDialogOpen(true)} />
          <TextFilter label="" value={searchName} onChange={setSearchName} width={100} placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <div style={{ display: 'flex', gap: 8, marginBottom: 4 }}>
        <button type="button" className="btn btn-primary btn-sm">후보자등록</button>
        <button type="button" className="btn btn-sm">위촉신청자 심사현황</button>
      </div>
      <BasicTable
        columns={columns}
        data={data}
        title="후보자(지원자) 신청현황"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={(p) => fetchData(p)}
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setSearchCode(emp.employeeCode);
          setSearchName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
