import { useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import FormTable from '../../../../components/shared/FormTable';
import { FormInput, FormSelect, FormTextarea } from '../../../../components/shared/FormField';
import { PaperclipIcon, TrashIcon } from '../../../../components/shared/icons';
import {
  ApprovalLineEditor,
  useApproval,
  type ApprovalLineStep,
  type ApprovalAttachment,
  type ApprovalDraftInput,
} from '../../../../components/shared/approval';

const DOC_TYPE_OPTIONS = [
  { label: '일반기안', value: '일반기안' },
  { label: '휴가신청서', value: '휴가신청서' },
  { label: '지출결의서', value: '지출결의서' },
  { label: '품의서', value: '품의서' },
  { label: '인사발령', value: '인사발령' },
  { label: '구매요청', value: '구매요청' },
];

function uid(): string {
  try {
    if (typeof crypto !== 'undefined' && crypto.randomUUID) return crypto.randomUUID();
  } catch { /* ignore */ }
  return `att-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
}

export default function ApprovalCompose() {
  const navigate = useNavigate();
  const fileRef = useRef<HTMLInputElement>(null);
  const { submit, saveDraft, loading } = useApproval();

  const [title, setTitle] = useState('');
  const [docType, setDocType] = useState(DOC_TYPE_OPTIONS[0].value);
  const [content, setContent] = useState('');
  const [line, setLine] = useState<ApprovalLineStep[]>([]);
  const [attachments, setAttachments] = useState<ApprovalAttachment[]>([]);

  const buildPayload = (action: 'draft' | 'submit'): ApprovalDraftInput => ({
    title: title.trim(),
    docType,
    content: content.trim(),
    line,
    attachments,
    action,
  });

  const handleFilePick = (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = e.target.files;
    if (!files) return;
    const added: ApprovalAttachment[] = Array.from(files).map((f) => ({
      id: uid(),
      fileName: f.name,
      fileSize: f.size,
    }));
    setAttachments((prev) => [...prev, ...added]);
    if (fileRef.current) fileRef.current.value = '';
  };

  const handleSaveDraft = async () => {
    if (!title.trim()) { window.alert('제목을 입력하세요.'); return; }
    const ok = await saveDraft(buildPayload('draft'));
    window.alert(ok ? '임시저장되었습니다.' : '임시저장에 실패했습니다. (서버 연결 확인)');
    if (ok) navigate('/groupware/approval/box');
  };

  const handleSubmit = async () => {
    if (!title.trim()) { window.alert('제목을 입력하세요.'); return; }
    if (line.length === 0) { window.alert('결재선을 1명 이상 지정하세요.'); return; }
    const ok = await submit(buildPayload('submit'));
    window.alert(ok ? '상신되었습니다.' : '상신에 실패했습니다. (서버 연결 확인)');
    if (ok) navigate('/groupware/approval/box');
  };

  return (
    <div className="page-content">
      <FormTable
        title="기안 작성"
        fields={[
          [
            { label: '제목', required: true, span: 3, value: <FormInput value={title} onChange={setTitle} width={400} /> },
          ],
          [
            { label: '문서종류', required: true, value: <FormSelect value={docType} onChange={setDocType} options={DOC_TYPE_OPTIONS} width={160} /> },
          ],
          [
            { label: '내용', span: 3, value: <FormTextarea value={content} onChange={setContent} rows={8} width={400} placeholder="기안 내용을 입력하세요." /> },
          ],
          [
            { label: '결재선', required: true, span: 3, value: <ApprovalLineEditor value={line} onChange={setLine} /> },
          ],
          [
            {
              label: '첨부파일',
              span: 3,
              value: (
                <div className="gw-attach">
                  <button type="button" className="btn btn-sm btn-outline-primary" onClick={() => fileRef.current?.click()}>
                    <PaperclipIcon size={14} /> 파일 선택
                  </button>
                  <input ref={fileRef} type="file" multiple className="gw-attach-input" onChange={handleFilePick} />
                  {attachments.length > 0 && (
                    <ul className="gw-attach-list">
                      {attachments.map((a) => (
                        <li key={a.id} className="gw-attach-item">
                          <span className="gw-attach-name">{a.fileName}</span>
                          <button
                            type="button"
                            className="btn btn-sm btn-danger"
                            onClick={() => setAttachments((prev) => prev.filter((x) => x.id !== a.id))}
                            aria-label="첨부 삭제"
                          >
                            <TrashIcon size={14} />
                          </button>
                        </li>
                      ))}
                    </ul>
                  )}
                </div>
              ),
            },
          ],
        ]}
      />

      <div className="page-actions-center mt-2">
        <button type="button" className="btn btn-outline-secondary" disabled={loading} onClick={() => navigate('/groupware/approval/box')}>
          취소
        </button>
        <button type="button" className="btn btn-outline-primary" disabled={loading} onClick={handleSaveDraft}>
          임시저장
        </button>
        <button type="button" className="btn btn-primary" disabled={loading} onClick={handleSubmit}>
          상신
        </button>
      </div>
    </div>
  );
}
