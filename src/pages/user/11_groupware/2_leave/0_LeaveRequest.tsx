import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, DateRangeFilter, SearchInput } from '../../../../components/shared/FilterField';
import FormTable from '../../../../components/shared/FormTable';
import { FormSelect, FormDate, FormTextarea } from '../../../../components/shared/FormField';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import {
  ApprovalLineEditor,
  ApprovalStatusBadge,
  useApproval,
  type ApprovalLineStep,
  type ApprovalDocStatus,
} from '../../../../components/shared/approval';
import { groupwareApi, type LeaveBalance } from '../../../../api/11_groupware';

const SUB_TABS = ['휴가신청', '신청현황'] as const;

const LEAVE_TYPE_OPTIONS = [
  { label: '연차', value: '연차' },
  { label: '반차(오전)', value: '반차(오전)' },
  { label: '반차(오후)', value: '반차(오후)' },
  { label: '병가', value: '병가' },
  { label: '경조사', value: '경조사' },
  { label: '공가', value: '공가' },
];

const LEAVE_TYPE_FILTER_OPTIONS = [{ label: '- 전체 -', value: '' }, ...LEAVE_TYPE_OPTIONS];

const STATUS_FILTER_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '대기', value: 'pending' },
  { label: '진행중', value: 'progress' },
  { label: '승인', value: 'approved' },
  { label: '반려', value: 'rejected' },
];

const listColumns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'docNumber', label: '문서번호', width: 130 },
  { key: 'leaveType', label: '휴가종류', width: 100, align: 'center' as const },
  { key: 'startDate', label: '시작일', width: 100, align: 'center' as const },
  { key: 'endDate', label: '종료일', width: 100, align: 'center' as const },
  { key: 'days', label: '일수', width: 60, align: 'right' as const },
  { key: 'reason', label: '사유', width: 220, align: 'left' as const },
  {
    key: 'status',
    label: '상태',
    width: 80,
    align: 'center' as const,
    render: (v: ApprovalDocStatus) => (v ? <ApprovalStatusBadge status={v} size="sm" /> : ''),
  },
  { key: 'createdAt', label: '신청일시', width: 140, align: 'center' as const },
];

/** 시작~종료일(반차는 0.5) 사이의 일수 계산 */
function calcDays(start: string, end: string, leaveType: string): number {
  if (leaveType.startsWith('반차')) return 0.5;
  if (!start || !end) return 0;
  const s = new Date(start);
  const e = new Date(end);
  const diff = Math.floor((e.getTime() - s.getTime()) / 86400000);
  return diff < 0 ? 0 : diff + 1;
}

export default function LeaveRequest() {
  const { submit, loading } = useApproval();

  const [activeTab, setActiveTab] = useState<string>(SUB_TABS[0]);
  const [balance, setBalance] = useState<LeaveBalance | null>(null);

  // 신청 폼 상태
  const [leaveType, setLeaveType] = useState(LEAVE_TYPE_OPTIONS[0].value);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [reason, setReason] = useState('');
  const [line, setLine] = useState<ApprovalLineStep[]>([]);

  // 현황 목록 상태
  const [filterType, setFilterType] = useState('');
  const [filterStatus, setFilterStatus] = useState('');
  const [filterStart, setFilterStart] = useState('');
  const [filterEnd, setFilterEnd] = useState('');
  const [filterName, setFilterName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const days = calcDays(startDate, endDate, leaveType);

  const loadBalance = () => {
    groupwareApi.getLeaveBalance()
      .then((res) => setBalance((res.data as LeaveBalance) ?? null))
      .catch(() => setBalance(null));
  };

  const fetchList = () => {
    groupwareApi.getLeaveRequests({
      employeeName: filterName || undefined,
      leaveType: filterType || undefined,
      status: filterStatus || undefined,
      startDate: filterStart ? filterStart.replace(/-/g, '') : undefined,
      endDate: filterEnd ? filterEnd.replace(/-/g, '') : undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = Array.isArray(result) ? result : (result?.content ?? []);
      setData((Array.isArray(list) ? list : []).map((r: any, i: number) => ({ ...r, _no: i + 1 })));
      setTotalCount(result?.totalElements ?? (Array.isArray(list) ? list.length : 0));
    }).catch(() => { setData([]); setTotalCount(0); });
  };

  useEffect(() => {
    loadBalance();
  }, []);

  useEffect(() => {
    if (activeTab === '신청현황') fetchList();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [activeTab]);

  const handleSubmit = async () => {
    if (!startDate || !endDate) { window.alert('휴가 기간을 선택하세요.'); return; }
    if (days <= 0) { window.alert('종료일이 시작일보다 빠릅니다.'); return; }
    if (line.length === 0) { window.alert('결재선을 1명 이상 지정하세요.'); return; }

    const title = `[휴가신청] ${leaveType} ${startDate}~${endDate} (${days}일)`;
    const content = `휴가종류: ${leaveType}\n기간: ${startDate} ~ ${endDate}\n일수: ${days}일\n사유: ${reason || '-'}`;
    const ok = await submit({ title, docType: '휴가신청서', content, line, action: 'submit' });
    window.alert(ok ? '휴가신청이 상신되었습니다.' : '상신에 실패했습니다. (서버 연결 확인)');
    if (ok) {
      setStartDate(''); setEndDate(''); setReason(''); setLine([]);
      loadBalance();
      setActiveTab('신청현황');
    }
  };

  return (
    <div className="page-content">
      <div className="stat-bar">
        <span className="stat-label">기준연도</span>
        <span className="stat-value">{balance?.year ?? new Date().getFullYear()}</span>
        <span className="stat-label">총 연차</span>
        <span className="stat-value">{balance?.totalDays ?? 0}일</span>
        <span className="stat-label">사용</span>
        <span className="stat-value">{balance?.usedDays ?? 0}일</span>
        <span className="stat-label">결재중</span>
        <span className="stat-value">{balance?.pendingDays ?? 0}일</span>
        <span className="stat-label">잔여 연차</span>
        <span className="stat-value">{balance?.remainingDays ?? 0}일</span>
      </div>

      <div className="sub-tabs mt-1">
        {SUB_TABS.map((tab) => (
          <button
            key={tab}
            type="button"
            className={`sub-tab${activeTab === tab ? ' active' : ''}`}
            onClick={() => setActiveTab(tab)}
          >
            {tab}
          </button>
        ))}
      </div>

      {activeTab === '휴가신청' ? (
        <div className="mt-1">
          <FormTable
            title="휴가 신청"
            fields={[
              [
                { label: '휴가종류', required: true, value: <FormSelect value={leaveType} onChange={setLeaveType} options={LEAVE_TYPE_OPTIONS} width={160} /> },
                { label: '일수', value: <span>{days}일</span> },
              ],
              [
                { label: '시작일', required: true, value: <FormDate value={startDate} onChange={setStartDate} width={160} /> },
                { label: '종료일', required: true, value: <FormDate value={endDate} onChange={setEndDate} width={160} /> },
              ],
              [
                { label: '사유', span: 3, value: <FormTextarea value={reason} onChange={setReason} rows={4} width={400} placeholder="휴가 사유를 입력하세요." /> },
              ],
              [
                { label: '결재선', required: true, span: 3, value: <ApprovalLineEditor value={line} onChange={setLine} /> },
              ],
            ]}
          />
          <div className="page-actions-center mt-2">
            <button type="button" className="btn btn-primary" disabled={loading} onClick={handleSubmit}>
              상신
            </button>
          </div>
        </div>
      ) : (
        <div className="mt-1">
          <FilterArea onSearch={fetchList}>
            <FilterRow>
              <SelectFilter label="휴가종류" value={filterType} onChange={setFilterType} options={LEAVE_TYPE_FILTER_OPTIONS} />
              <SelectFilter label="상태" value={filterStatus} onChange={setFilterStatus} options={STATUS_FILTER_OPTIONS} />
              <SearchInput value={filterName} onChange={setFilterName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
            </FilterRow>
            <FilterRow>
              <DateRangeFilter label="신청일자" startDate={filterStart} endDate={filterEnd} onStartDateChange={setFilterStart} onEndDateChange={setFilterEnd} />
            </FilterRow>
          </FilterArea>

          <BasicTable
            columns={listColumns}
            data={data}
            title="휴가 신청현황"
            totalCount={totalCount}
            scrollable
          />
        </div>
      )}

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => setFilterName(emp.employeeName)}
        title="사원 선택"
      />
    </div>
  );
}
