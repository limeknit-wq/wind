import { useCallback, useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { SelectFilter, TextFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { ArrowLeftIcon } from '../../../../components/shared/icons';
import { groupwareApi } from '../../../../api/11_groupware';
import { noticeApi } from '../../../../api/13_notice';
import { AuditLogPanel, type AuditEntry } from '../../../../components/shared/rbac';
import {
  ApprovalActionBar,
  ApprovalLineEditor,
  ApprovalStatusBadge,
  ApprovalTimeline,
  useApproval,
  type ApprovalActionType,
  type ApprovalBoxType,
  type ApprovalDocStatus,
  type ApprovalDocument,
} from '../../../../components/shared/approval';
import '../13_notice.css';

const SUB_TABS: { label: string; box: ApprovalBoxType }[] = [
  { label: '작성자 상신함', box: 'sent' },
  { label: '결재자 결재함', box: 'received' },
];

const DOC_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '환수금', value: '내용증명-환수금' },
  { label: '정착지원금', value: '내용증명-정착지원금' },
  { label: '대여금', value: '내용증명-대여금' },
  { label: '물품반환', value: '내용증명-물품반환' },
  { label: '보증보험', value: '내용증명-보증보험' },
  { label: '고객정보', value: '내용증명-고객정보' },
  { label: '해촉', value: '내용증명-해촉' },
  { label: '미수금', value: '내용증명-미수금' },
  { label: '계약자료', value: '내용증명-계약자료' },
  { label: '전산ID', value: '내용증명-전산ID' },
];

const columns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'docNumber', label: '문서번호', width: 130 },
  { key: 'title', label: '제목', width: 260, align: 'left' as const },
  { key: 'docType', label: '통지 종류', width: 140 },
  { key: 'drafterName', label: '기안자', width: 90 },
  {
    key: 'status',
    label: '상태',
    width: 80,
    align: 'center' as const,
    render: (v: ApprovalDocStatus) => (v ? <ApprovalStatusBadge status={v} size="sm" /> : ''),
  },
  { key: 'createdAt', label: '상신일시', width: 140 },
];

/** 로그인 사용자 사원코드 */
function getCurrentEmployeeCode(): string {
  try {
    const raw = localStorage.getItem('user');
    if (!raw) return '';
    const u = JSON.parse(raw);
    return u?.employeeCode || u?.employee_code || '';
  } catch {
    return '';
  }
}

/* ── 상세 패널 (결재 진행/처리) ── */
function NoticeBoxDetail({ docId, onBack }: { docId: string; onBack: () => void }) {
  const [doc, setDoc] = useState<ApprovalDocument | null>(null);
  const [loading, setLoading] = useState(false);
  const { approve, reject, returnDoc, loading: acting } = useApproval();

  const load = useCallback(() => {
    setLoading(true);
    groupwareApi.getDocument(docId)
      .then((res) => setDoc((res.data as ApprovalDocument) ?? null))
      .catch(() => setDoc(null))
      .finally(() => setLoading(false));
  }, [docId]);

  useEffect(() => { load(); }, [load]);

  const myCode = getCurrentEmployeeCode();
  const currentStep = doc?.line?.find((s) => s.status === 'current');
  const canAct = !!currentStep && (!myCode || currentStep.employeeCode === myCode);

  const handleAction = async (type: ApprovalActionType, comment: string) => {
    const fn = type === 'approve' ? approve : type === 'reject' ? reject : returnDoc;
    const ok = await fn(docId, comment);
    if (ok) {
      window.alert('처리되었습니다.');
      onBack();
    } else {
      window.alert('처리에 실패했습니다. (서버 연결 확인)');
    }
  };

  return (
    <div className="page-content">
      <div className="page-top-bar">
        <button type="button" className="btn btn-sm btn-outline-secondary" onClick={onBack}>
          <ArrowLeftIcon size={16} /> 목록
        </button>
        {doc?.status && <ApprovalStatusBadge status={doc.status} />}
      </div>

      {loading ? (
        <div className="info-box mt-1">불러오는 중...</div>
      ) : !doc ? (
        <div className="info-box mt-1">문서를 불러올 수 없습니다. (서버 연결 확인)</div>
      ) : (
        <div className="form-stack mt-1">
          <FormTable
            title="문서 정보"
            fields={[
              [
                { label: '문서번호', value: doc.docNumber || '-' },
                { label: '통지 종류', value: doc.docType || '-' },
              ],
              [
                { label: '제목', span: 3, value: doc.title || '-' },
              ],
              [
                { label: '기안자', value: doc.drafterName || '-' },
                { label: '상신일시', value: doc.createdAt || '-' },
              ],
              [
                { label: '내용', span: 3, value: <div className="gw-doc-content">{doc.content || '-'}</div> },
              ],
            ]}
          />

          <div>
            <div className="section-title">결재 진행</div>
            <ApprovalTimeline steps={doc.line ?? []} drafterName={doc.drafterName} drafterOrgName={doc.drafterOrgName} />
          </div>

          <div>
            <div className="section-title">결재선</div>
            <ApprovalLineEditor value={doc.line ?? []} onChange={() => { /* 읽기전용 */ }} readOnly />
          </div>

          {canAct && (
            <ApprovalActionBar
              disabled={acting}
              onApprove={(c) => handleAction('approve', c)}
              onReject={(c) => handleAction('reject', c)}
              onReturn={(c) => handleAction('return', c)}
            />
          )}
        </div>
      )}
    </div>
  );
}

export default function NoticeBox() {
  const [activeTab, setActiveTab] = useState(0);
  const [keyword, setKeyword] = useState('');
  const [docType, setDocType] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [auditLogs, setAuditLogs] = useState<AuditEntry[]>([]);
  const [selectedId, setSelectedId] = useState<string | null>(null);

  // 감사로그 서브탭 (결재함 다음 위치) — 현재 전체 노출. 추후 역할 부여 시 게이팅만 추가.
  const auditTabIndex = SUB_TABS.length;
  const isAudit = activeTab === auditTabIndex;

  const fetchData = useCallback(() => {
    if (isAudit) {
      noticeApi.getAuditLogs({
        actor: keyword || undefined,
        startDate: startDate ? startDate.replace(/-/g, '') : undefined,
        endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      }).then((res) => {
        const result = res.data as any;
        const arr = Array.isArray(result) ? result : (result?.content ?? []);
        setAuditLogs(Array.isArray(arr) ? arr : []);
      }).catch(() => {
        setAuditLogs([]);
      });
      return;
    }
    groupwareApi.getDocuments({
      boxType: SUB_TABS[activeTab].box,
      keyword: keyword || undefined,
      docType: docType || undefined,
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = Array.isArray(result) ? result : (result?.content ?? []);
      setData((Array.isArray(list) ? list : []).map((r: any, i: number) => ({ ...r, _no: i + 1 })));
      setTotalCount(result?.totalElements ?? (Array.isArray(list) ? list.length : 0));
    }).catch(() => {
      setData([]);
      setTotalCount(0);
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [isAudit, activeTab, keyword, docType, startDate, endDate]);

  useEffect(() => {
    fetchData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [activeTab]);

  if (selectedId) {
    return <NoticeBoxDetail docId={selectedId} onBack={() => { setSelectedId(null); fetchData(); }} />;
  }

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData}>
        <FilterRow>
          {isAudit ? (
            <>
              <TextFilter label="수행자" value={keyword} onChange={setKeyword} placeholder="수행자명/사번" width={160} />
              <DateRangeFilter label="일시" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
            </>
          ) : (
            <>
              <SelectFilter label="통지 종류" value={docType} onChange={setDocType} options={DOC_TYPE_OPTIONS} />
              <TextFilter label="제목/기안자" value={keyword} onChange={setKeyword} placeholder="검색어" width={160} />
              <DateRangeFilter label="상신일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
            </>
          )}
        </FilterRow>
      </FilterArea>

      <div className="sub-tabs">
        {SUB_TABS.map((tab, idx) => (
          <button
            key={tab.box}
            type="button"
            className={`sub-tab${activeTab === idx ? ' active' : ''}`}
            onClick={() => setActiveTab(idx)}
          >
            {tab.label}
          </button>
        ))}
        <button
          type="button"
          className={`sub-tab${activeTab === auditTabIndex ? ' active' : ''}`}
          onClick={() => setActiveTab(auditTabIndex)}
        >
          감사로그
        </button>
      </div>

      <div className="mt-1">
        {isAudit ? (
          <AuditLogPanel entries={auditLogs} title="감사로그" />
        ) : (
          <BasicTable
            columns={columns}
            data={data}
            title={`${SUB_TABS[activeTab].label} — 승인요청현황`}
            totalCount={totalCount}
            onRowClick={(row) => row?.id && setSelectedId(String(row.id))}
            scrollable
          />
        )}
      </div>
    </div>
  );
}
