import { useCallback, useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { SelectFilter, TextFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { ArrowLeftIcon } from '../../../../components/shared/icons';
import { groupwareApi } from '../../../../api/11_groupware';
import {
  ApprovalActionBar,
  ApprovalLineEditor,
  ApprovalStatusBadge,
  ApprovalTimeline,
  useApproval,
  type ApprovalActionType,
  type ApprovalDocStatus,
  type ApprovalDocument,
} from '../../../../components/shared/approval';

/**
 * 그룹웨어 승인함 (결재자/관리자 전용).
 *
 * - 특정 문서종류(docType: 휴가신청서 / 지출결의서)의 '수신함(received)' 문서를 조회해
 *   목록 → 상세 → 승인/반려/보완 처리까지 한 화면에서 처리한다.
 * - 휴가·지출 두 모듈에서 docType만 바꿔 재사용한다.
 */

const STATUS_FILTER_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '대기', value: 'pending' },
  { label: '진행중', value: 'progress' },
  { label: '승인', value: 'approved' },
  { label: '반려', value: 'rejected' },
];

const columns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'docNumber', label: '문서번호', width: 130 },
  { key: 'title', label: '제목', width: 300, align: 'left' as const },
  { key: 'drafterName', label: '기안자', width: 90, align: 'center' as const },
  {
    key: 'status',
    label: '상태',
    width: 80,
    align: 'center' as const,
    render: (v: ApprovalDocStatus) => (v ? <ApprovalStatusBadge status={v} size="sm" /> : ''),
  },
  { key: 'createdAt', label: '상신일시', width: 140, align: 'center' as const },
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
function InboxDetail({ docId, onBack }: { docId: string; onBack: () => void }) {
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
    <div>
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
                { label: '문서종류', value: doc.docType || '-' },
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

interface Props {
  /** 조회할 문서종류 (예: '휴가신청서', '지출결의서') */
  docType: string;
  /** 목록 제목 */
  title?: string;
}

export default function ApprovalInbox({ docType, title = '승인처리' }: Props) {
  const [keyword, setKeyword] = useState('');
  const [status, setStatus] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const fetchData = useCallback(() => {
    groupwareApi.getDocuments({
      boxType: 'received',
      docType,
      keyword: keyword || undefined,
      status: status || undefined,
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
  }, [docType, keyword, status, startDate, endDate]);

  useEffect(() => {
    fetchData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [docType]);

  if (selectedId) {
    return <InboxDetail docId={selectedId} onBack={() => { setSelectedId(null); fetchData(); }} />;
  }

  return (
    <div>
      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <SelectFilter label="상태" value={status} onChange={setStatus} options={STATUS_FILTER_OPTIONS} />
          <TextFilter label="제목/기안자" value={keyword} onChange={setKeyword} placeholder="검색어" width={160} />
          <DateRangeFilter label="상신일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={data}
        title={title}
        totalCount={totalCount}
        onRowClick={(row) => row?.id && setSelectedId(String(row.id))}
        scrollable
      />
    </div>
  );
}
