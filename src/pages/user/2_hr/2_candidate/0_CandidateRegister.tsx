import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput, TextFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import CandidateRegisterModal from './CandidateRegisterModal';
import AppointDocModal from './AppointDocModal';

const BU_STATUS_OPTIONS = [
  { label: '전체', value: '' },
  { label: '신청', value: '01' },
  { label: '사업단승인', value: '02' },
  { label: '사업단반려', value: '03' },
];

const HQ_STATUS_OPTIONS = [
  { label: '전체', value: '' },
  { label: '본사승인', value: '02' },
  { label: '본사반려', value: '03' },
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

export default function CandidateRegister() {
  const [data, setData] = useState<any[]>([]);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [registerModalOpen, setRegisterModalOpen] = useState(false);
  const [registerModalData, setRegisterModalData] = useState<any>(null);
  const [appointDocModalOpen, setAppointDocModalOpen] = useState(false);
  const [appointDocModalData, setAppointDocModalData] = useState<any>(null);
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
  const [statusCounts, setStatusCounts] = useState<{ applied: number; buApproved: number; hqApproved: number }>({ applied: 0, buApproved: 0, hqApproved: 0 });

  const handleOpenAppointDoc = useCallback((row: any) => {
    setAppointDocModalData(row);
    setAppointDocModalOpen(true);
  }, []);

  /* ── 테이블 컬럼 정의 (MegaNet txt 파일 기준 36컬럼) ── */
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
    { key: 'g_sign', label: '문자발송', children: [
      { key: 'electronicSignSend', label: '전자서명', width: 60,
        render: (_v: any, _row: any) => (
          <button type="button" className="btn btn-sm"
            style={{ padding: '1px 6px', fontSize: 11 }}
            onClick={(e) => { e.stopPropagation(); alert('전자서명 발송 기능은 준비 중입니다.'); }}>
            발송
          </button>
        ),
      },
      { key: 'signSmsSent', label: '발송여부', width: 60 },
      { key: 'signSmsSentDate', label: '발송일시', width: 140 },
      { key: 'requiredAttachment', label: '필수첨부파일', width: 80 },
    ]},
    { key: 'electronicSignatureYn', label: '전자서명여부', width: 70 },
    { key: 'electronicSignatureDatetime', label: '전자서명완료일시', width: 140 },
    { key: 'g_doc', label: '위촉서류', children: [
      { key: 'appointDocConfirm', label: '확인', width: 50,
        render: (_v: any, row: any) => (
          <button type="button" className="btn btn-sm"
            style={{ padding: '1px 6px', fontSize: 11 }}
            onClick={(e) => { e.stopPropagation(); handleOpenAppointDoc(row); }}>
            Q
          </button>
        ),
      },
      { key: 'appointDocCount', label: '건수', width: 40 },
    ]},
    { key: 'appointContractPrint', label: '위촉계약서발행', width: 80,
      render: () => (
        <button type="button" className="btn btn-sm"
          style={{ padding: '1px 6px', fontSize: 11 }}
          onClick={(e) => { e.stopPropagation(); alert('위촉계약서 발행 기능은 준비 중입니다.'); }}>
          수기생성
        </button>
      ),
    },
    { key: 'appointContractExtra', label: '위촉계약서추가처리', width: 90 },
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

  const fetchData = (page = 0) => {
    const sc = getStoreCode(orgValues);
    const sd = startDate ? startDate.replace(/-/g, '') : undefined;
    const ed = endDate ? endDate.replace(/-/g, '') : undefined;

    hrApi.getCandidates({
      storeCode: sc,
      startDate: sd,
      endDate: ed,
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
        electronicSignatureDatetime: row.electronicSignatureDatetime ? String(row.electronicSignatureDatetime).slice(0, 19) : '',
      }));
      setData(mapped);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
      setTotalPages(result.totalPages ?? 1);
      setCurrentPage(page);
    });

    // 심사현황 카운트 조회
    hrApi.getCandidatesSummary({ storeCode: sc, startDate: sd, endDate: ed }).then((res) => {
      const result = res.data as any;
      const counts = result.content?.[0] ?? result ?? {};
      setStatusCounts({
        applied: counts.applied ?? 0,
        buApproved: counts.buApproved ?? 0,
        hqApproved: counts.hqApproved ?? 0,
      });
    }).catch(() => {});
  };

  const handleRowClick = (row: any) => {
    setRegisterModalData(row);
    setRegisterModalOpen(true);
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
          <CheckboxFilter label="" checked={excludeHqApproval} onChange={setExcludeHqApproval} text="본사승인건 제외" />
          <span className="filter-label">사원</span>
          <SearchInput value={searchCode} onChange={setSearchCode} placeholder="사번/성명" onSearch={() => setEmployeeDialogOpen(true)} />
          <TextFilter label="" value={searchName} onChange={setSearchName} width={100} placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <div style={{ display: 'flex', gap: 8, marginBottom: 4, alignItems: 'center' }}>
        <button type="button" className="btn btn-primary btn-sm" onClick={() => { setRegisterModalData(null); setRegisterModalOpen(true); }}>+ 후보자 등록</button>
        <span style={{ fontSize: 12, fontWeight: 600 }}>
          ▣위촉신청자 심사현황▶▶
          {' '}신청 <strong>{statusCounts.applied}</strong>
          {' '}사업단 승인 <strong>{statusCounts.buApproved}</strong>
          {' '}본사 승인 <strong>{statusCounts.hqApproved}</strong>
        </span>
      </div>
      <BasicTable
        columns={columns}
        data={data}
        title="후보자(지원자) 신청현황"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={(p) => fetchData(p)}
        onRowClick={handleRowClick}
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

      <CandidateRegisterModal
        open={registerModalOpen}
        onClose={() => setRegisterModalOpen(false)}
        data={registerModalData}
      />

      <AppointDocModal
        open={appointDocModalOpen}
        onClose={() => setAppointDocModalOpen(false)}
        data={appointDocModalData}
      />
    </div>
  );
}
