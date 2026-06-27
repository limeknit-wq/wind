import { useCallback, useEffect, useState } from 'react';
import FormTable from '../../../../components/shared/FormTable';
import { ArrowLeftIcon } from '../../../../components/shared/icons';
import { groupwareApi } from '../../../../api/11_groupware';
import {
  ApprovalActionBar,
  ApprovalLineEditor,
  ApprovalStatusBadge,
  ApprovalTimeline,
  useApproval,
  type ApprovalActionType,
  type ApprovalDocument,
} from '../../../../components/shared/approval';

interface Props {
  /** 결재함에서 행 선택 시 전달. 단독 라우트 진입 시 미지정 */
  docId?: string;
  onBack?: () => void;
}

/** 로그인 사용자 사원코드 (없으면 빈 문자열) */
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

export default function ApprovalDetail({ docId, onBack }: Props) {
  const [doc, setDoc] = useState<ApprovalDocument | null>(null);
  const [loading, setLoading] = useState(false);
  const { approve, reject, returnDoc, loading: acting } = useApproval();

  const load = useCallback(() => {
    if (!docId) { setDoc(null); return; }
    setLoading(true);
    groupwareApi.getDocument(docId)
      .then((res) => setDoc((res.data as ApprovalDocument) ?? null))
      .catch(() => setDoc(null))
      .finally(() => setLoading(false));
  }, [docId]);

  useEffect(() => { load(); }, [load]);

  // 단독 라우트 진입(문서 미선택)
  if (!docId) {
    return (
      <div className="page-content">
        <div className="info-box">결재함에서 문서를 선택하면 상세 내용이 표시됩니다.</div>
      </div>
    );
  }

  const myCode = getCurrentEmployeeCode();
  const currentStep = doc?.line?.find((s) => s.status === 'current');
  // 결재자 본인 차례일 때만 액션 노출. (사용자 정보가 없으면 차례인 결재자에게 노출)
  const canAct = !!currentStep && (!myCode || currentStep.employeeCode === myCode);

  const handleAction = async (type: ApprovalActionType, comment: string) => {
    if (!docId) return;
    const fn = type === 'approve' ? approve : type === 'reject' ? reject : returnDoc;
    const ok = await fn(docId, comment);
    if (ok) {
      window.alert('처리되었습니다.');
      onBack?.();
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
                { label: '문서종류', value: doc.docType || '-' },
              ],
              [
                { label: '제목', span: 3, value: doc.title || '-' },
              ],
              [
                { label: '기안자', value: doc.drafterName || '-' },
                { label: '기안일시', value: doc.createdAt || '-' },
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
            <ApprovalLineEditor value={doc.line ?? []} onChange={() => { /* 상세는 읽기전용 */ }} readOnly />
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
