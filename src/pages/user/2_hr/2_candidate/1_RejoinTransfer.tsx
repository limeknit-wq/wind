import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, RadioFilter, SelectFilter, DateRangeFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const TRANSFER_DIRECTION_OPTIONS = [
  { label: '전입기준', value: 'in' },
  { label: '전출기준', value: 'out' },
];

const PROGRESS_OPTIONS = [
  { label: '전체', value: '' },
  { label: '신청', value: '01' },
  { label: '사업단승인', value: '02' },
  { label: '본사승인', value: '03' },
];

// ── 탭1: 재입사(전출입)신청관리 ──
const TAB1_COLUMNS = [
  { key: '_no', label: 'NO', width: 40 },
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'employeeCategory', label: '사원구분', width: 70 },
  { key: 'moveType', label: '이동구분', width: 140 },
  { key: 'collectionBU', label: '수금사업단', width: 80 },
  { key: 'progressStatus', label: '처리상태', width: 70 },
  { key: 'approvalDate', label: '승인일자', width: 90 },
  { key: 'g_applicant', label: '신청인정보(기존메가넷입력정보)', children: [
    { key: 'employeeCode', label: '사원코드', width: 80 },
    { key: 'employeeName', label: '사원명', width: 80 },
    { key: 'contractYn', label: '계약유무', width: 60 },
    { key: 'resignDate', label: '퇴사일', width: 90 },
  ]},
  { key: 'g_from', label: '전출소속', children: [
    { key: 'fromBUName', label: '사업단명', width: 100 },
    { key: 'fromHQName', label: '본부명', width: 80 },
    { key: 'fromBranchName', label: '지점명', width: 80 },
  ]},
  { key: 'g_to', label: '전입소속', children: [
    { key: 'toBUName', label: '사업단명', width: 100 },
    { key: 'toHQName', label: '본부명', width: 80 },
    { key: 'toBranchName', label: '지점명', width: 80 },
    { key: 'toCenterName', label: '센터명', width: 80 },
    { key: 'toTeamName', label: '팀명', width: 80 },
  ]},
  { key: 'attachmentFileName', label: '첨부파일명', width: 180,
    render: (_v: any, _row: any) => (
      <span style={{ display: 'inline-flex', gap: 2 }}>
        <button type="button" className="btn btn-sm" style={{ padding: '1px 6px', fontSize: 11 }}
          onClick={(e) => { e.stopPropagation(); alert('첨부 기능은 준비 중입니다.'); }}>첨부</button>
        <button type="button" className="btn btn-danger btn-sm" style={{ padding: '1px 6px', fontSize: 11 }}
          onClick={(e) => { e.stopPropagation(); alert('삭제 기능은 준비 중입니다.'); }}>삭제</button>
      </span>
    ),
  },
];

// ── 탭2: 사업단승인 ──
const TAB2_COLUMNS = [
  { key: '_no', label: 'NO', width: 40 },
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'applicationCategory', label: '신청구분', width: 70 },
  { key: 'collectionBU', label: '수금사업단', width: 80 },
  { key: 'g_target', label: '신청대상', children: [
    { key: 'employeeCode', label: '사원코드', width: 80 },
    { key: 'employeeName', label: '사원명', width: 80 },
    { key: 'resignDate', label: '퇴사일', width: 90 },
    { key: 'contractYn', label: '계약유무', width: 60 },
  ]},
  { key: 'g_from2', label: '전출소속', children: [
    { key: 'fromBUName', label: '사업단명', width: 100 },
    { key: 'fromHQName', label: '본부명', width: 80 },
    { key: 'fromBranchName', label: '지점명', width: 80 },
  ]},
  { key: 'g_to2', label: '전입소속', children: [
    { key: 'toBUName', label: '사업단명', width: 100 },
    { key: 'toHQName', label: '본부명', width: 80 },
    { key: 'toBranchName', label: '지점명', width: 80 },
    { key: 'toCenterName', label: '센터명', width: 80 },
    { key: 'toTeamName', label: '팀명', width: 80 },
  ]},
  { key: 'requestDocCheck', label: '요청서류확인', width: 80 },
  { key: 'g_bu_approval', label: '사업단 승인', children: [
    { key: 'buApprovalStatus', label: '처리상태', width: 80 },
    { key: 'buApprovalDate', label: '승인일자', width: 90 },
    { key: 'buApprovalEmployee', label: '승인사원', width: 80 },
  ]},
];

// ── 탭3: 본사승인 ──
const TAB3_COLUMNS = [
  { key: '_no', label: 'NO', width: 40 },
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'applicationCategory', label: '신청구분', width: 70 },
  { key: 'collectionBU', label: '수금사업단', width: 80 },
  { key: 'g_target3', label: '신청대상', children: [
    { key: 'employeeCode', label: '사원코드', width: 80 },
    { key: 'employeeName', label: '사원명', width: 80 },
    { key: 'resignDate', label: '퇴사일', width: 90 },
    { key: 'contractYn', label: '계약유무', width: 60 },
  ]},
  { key: 'g_from3', label: '전출소속', children: [
    { key: 'fromBUName', label: '사업단명', width: 100 },
    { key: 'fromHQName', label: '본부명', width: 80 },
    { key: 'fromBranchName', label: '지점명', width: 80 },
  ]},
  { key: 'g_to3', label: '전입소속', children: [
    { key: 'toBUName', label: '사업단명', width: 100 },
    { key: 'toHQName', label: '본부명', width: 80 },
    { key: 'toBranchName', label: '지점명', width: 80 },
    { key: 'toCenterName', label: '센터명', width: 80 },
    { key: 'toTeamName', label: '팀명', width: 80 },
  ]},
  { key: 'requestDocCheck', label: '요청서류확인', width: 80 },
  { key: 'g_hq_approval', label: '본사 승인', children: [
    { key: 'hqApprovalStatus', label: '처리상태', width: 80 },
    { key: 'hqApprovalDate', label: '승인일자', width: 90 },
    { key: 'hqApprovalEmployee', label: '승인사원', width: 80 },
  ]},
];

type TabType = 'manage' | 'buApproval' | 'hqApproval';

export default function RejoinTransfer() {
  const [data, setData] = useState<any[]>([]);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '']);
  const [transferDirection, setTransferDirection] = useState('in');
  const [progressStatus, setProgressStatus] = useState('');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [searchCode, setSearchCode] = useState('');
  const [searchName, setSearchName] = useState('');
  const [activeTab, setActiveTab] = useState<TabType>('manage');
  const [selectedRows, setSelectedRows] = useState<number[]>([]);

  const getGubun = (tab: TabType) => {
    switch (tab) {
      case 'buApproval': return 'P2';
      case 'hqApproval': return 'P3';
      default: return 'P1';
    }
  };

  const fetchData = useCallback((page = 0) => {
    hrApi.getTransfers({
      storeCode: getStoreCode(orgValues),
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      progressStatus: progressStatus || undefined,
      employeeCode: searchCode || undefined,
      gubun: getGubun(activeTab),
      belongBasis: transferDirection === 'out' ? 'B' : 'A',
      page,
      size: 100,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      const numbered = (Array.isArray(items) ? items : []).map((item: any, i: number) => ({
        ...item,
        _no: page * 100 + i + 1,
      }));
      setData(numbered);
      setTotalCount(result.totalElements ?? numbered.length);
      setTotalPages(result.totalPages ?? 1);
      setCurrentPage(page);
      setSelectedRows([]);
    }).catch((err) => {
      console.error('전보/복직 조회 실패:', err);
      setData([]);
      setTotalCount(0);
      setTotalPages(0);
    });
  }, [orgValues, startDate, endDate, progressStatus, searchCode, activeTab, transferDirection]);

  const handleAddRow = () => {
    alert('행추가 기능은 준비 중입니다.');
  };

  const handleDeleteRows = () => {
    if (selectedRows.length === 0) {
      alert('삭제할 행을 선택하세요.');
      return;
    }
    alert('행삭제 기능은 준비 중입니다.');
  };

  const handleTabChange = (tab: TabType) => {
    setActiveTab(tab);
    setSelectedRows([]);
    // fetchData will re-trigger due to activeTab in deps
  };

  const getColumns = () => {
    switch (activeTab) {
      case 'buApproval': return TAB2_COLUMNS;
      case 'hqApproval': return TAB3_COLUMNS;
      default: return TAB1_COLUMNS;
    }
  };

  const getTitle = () => {
    switch (activeTab) {
      case 'buApproval': return '사업단승인';
      case 'hqApproval': return '본사승인';
      default: return '재입사(전출입)신청내역서';
    }
  };

  const tabStyle = (tab: TabType): React.CSSProperties => ({
    padding: '6px 16px',
    cursor: 'pointer',
    fontSize: 13,
    fontWeight: activeTab === tab ? 700 : 400,
    borderBottom: activeTab === tab ? '2px solid #4361ee' : '2px solid transparent',
    color: activeTab === tab ? '#4361ee' : '#666',
    background: 'none',
    border: 'none',
    borderBottomWidth: 2,
    borderBottomStyle: 'solid',
    borderBottomColor: activeTab === tab ? '#4361ee' : 'transparent',
  });

  return (
    <div className="page-content">
      <FilterArea onSearch={() => fetchData(0)} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={3} />
          <RadioFilter label="" value={transferDirection} onChange={setTransferDirection} options={TRANSFER_DIRECTION_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="신청일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="진행상태" value={progressStatus} onChange={setProgressStatus} options={PROGRESS_OPTIONS} width={100} />
          <SearchInput value={searchCode} onChange={setSearchCode} placeholder="사원" onSearch={() => setEmployeeDialogOpen(true)} />
          <TextFilter label="" value={searchName} onChange={setSearchName} width={100} placeholder="사원명" />
        </FilterRow>
      </FilterArea>

      {/* 탭 */}
      <div style={{ display: 'flex', gap: 0, borderBottom: '1px solid #ddd', marginBottom: 4 }}>
        <button type="button" style={tabStyle('manage')} onClick={() => handleTabChange('manage')}>재입사(전출입)신청관리</button>
        <button type="button" style={tabStyle('buApproval')} onClick={() => handleTabChange('buApproval')}>사업단승인</button>
        <button type="button" style={tabStyle('hqApproval')} onClick={() => handleTabChange('hqApproval')}>본사승인</button>
      </div>

      {activeTab === 'manage' && (
        <div style={{ fontSize: 12, color: '#666', marginBottom: 2 }}>
          * 전입소속 선택 후 신청인 정보 검색이 가능합니다.
        </div>
      )}

      <BasicTable
        columns={getColumns()}
        data={data}
        title={getTitle()}
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={(p) => fetchData(p)}
        selectable
        selectedRows={selectedRows}
        onSelectedRowsChange={setSelectedRows}
        showRowActions={activeTab === 'manage'}
        onAddRow={handleAddRow}
        onDeleteRows={handleDeleteRows}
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
