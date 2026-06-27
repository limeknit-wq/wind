import { useMemo, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import FormTable from '../../../../components/shared/FormTable';
import { FormInput, FormSelect, FormDate, FormTextarea } from '../../../../components/shared/FormField';
import { PaperclipIcon, TrashIcon } from '../../../../components/shared/icons';
import {
  ApprovalLineEditor,
  useApproval,
  type ApprovalLineStep,
  type ApprovalDraftInput,
} from '../../../../components/shared/approval';
import { noticeApi } from '../../../../api/13_notice';
import type { NoticeAttachment, NoticeDraftInput, NoticeTemplateType } from '../../../../types/notice';
import { formatClaimAmount, parseAmount, withComma } from '../utils/koreanAmount';
import { TEMPLATE_TYPE_OPTIONS, templateTypeLabel, defaultTemplate, fillTemplate } from '../utils/templates';
import '../13_notice.css';

function uid(): string {
  try {
    if (typeof crypto !== 'undefined' && crypto.randomUUID) return crypto.randomUUID();
  } catch { /* ignore */ }
  return `att-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
}

const emptyParty = { name: '', orgName: '', zipCode: '', address: '', phone: '' };

export default function NoticeCompose() {
  const navigate = useNavigate();
  const fileRef = useRef<HTMLInputElement>(null);
  const { submit, loading } = useApproval();

  const [templateType, setTemplateType] = useState<NoticeTemplateType>(TEMPLATE_TYPE_OPTIONS[0].value);
  const [title, setTitle] = useState(defaultTemplate(TEMPLATE_TYPE_OPTIONS[0].value).title);
  const [body, setBody] = useState(defaultTemplate(TEMPLATE_TYPE_OPTIONS[0].value).body);
  const [receiver, setReceiver] = useState({ ...emptyParty });
  const [sender, setSender] = useState({ ...emptyParty });
  const [amountText, setAmountText] = useState('');
  const [dueDate, setDueDate] = useState('');
  const [line, setLine] = useState<ApprovalLineStep[]>([]);
  const [attachments, setAttachments] = useState<NoticeAttachment[]>([]);
  const [showPreview, setShowPreview] = useState(false);

  const amount = parseAmount(amountText);
  const amountFormatted = formatClaimAmount(amount);

  // 템플릿 종류 변경 시 제목/본문을 해당 템플릿으로 전환
  const handleTemplateChange = (type: string) => {
    const t = type as NoticeTemplateType;
    setTemplateType(t);
    const tpl = defaultTemplate(t);
    setTitle(tpl.title);
    setBody(tpl.body);
  };

  const setReceiverField = (key: keyof typeof emptyParty, value: string) =>
    setReceiver((prev) => ({ ...prev, [key]: value }));
  const setSenderField = (key: keyof typeof emptyParty, value: string) =>
    setSender((prev) => ({ ...prev, [key]: value }));

  // 미리보기/결재 본문: 치환 토큰을 실제 값으로 채운 텍스트
  const filledBody = useMemo(
    () => fillTemplate(body, {
      receiver: receiver.name,
      sender: sender.name || '(발신인)',
      claimAmount: amountFormatted || '________',
      dueDate: dueDate || '________',
    }),
    [body, receiver.name, sender.name, amountFormatted, dueDate],
  );

  const buildNoticeDraft = (status: NoticeDraftInput['status']): NoticeDraftInput => ({
    templateType,
    title: title.trim(),
    receiver,
    sender,
    claimAmount: amount || undefined,
    body,
    attachments,
    status,
  });

  const handleFilePick = (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = e.target.files;
    if (!files) return;
    const added: NoticeAttachment[] = Array.from(files).map((f) => ({
      id: uid(),
      fileName: f.name,
      fileSize: f.size,
    }));
    setAttachments((prev) => [...prev, ...added]);
    if (fileRef.current) fileRef.current.value = '';
  };

  const handleSaveDraft = async () => {
    if (!title.trim()) { window.alert('제목을 입력하세요.'); return; }
    try {
      await noticeApi.createDocument(buildNoticeDraft('draft'));
      window.alert('임시저장되었습니다.');
      navigate('/notice/box');
    } catch {
      window.alert('임시저장에 실패했습니다. (서버 연결 확인)');
    }
  };

  const handleSubmit = async () => {
    if (!title.trim()) { window.alert('제목을 입력하세요.'); return; }
    if (!receiver.name.trim()) { window.alert('수신인을 입력하세요.'); return; }
    if (line.length === 0) { window.alert('결재선을 1명 이상 지정하세요.'); return; }

    // 승인요청 전송 = groupware 결재엔진 재사용 (line만 채움, step.status 임의지정 금지)
    const payload: ApprovalDraftInput = {
      title: title.trim(),
      docType: `내용증명-${templateTypeLabel(templateType)}`,
      content: `${filledBody}\n\n[청구금액] ${amountFormatted || '-'}`,
      line,
      attachments,
      action: 'submit',
    };
    const ok = await submit(payload);
    if (ok) {
      // 통지 고유 데이터도 함께 보존 (실패해도 승인요청 결과에는 영향 없음)
      noticeApi.createDocument(buildNoticeDraft('pending')).catch(() => { /* ignore */ });
      window.alert('승인요청이 전송되었습니다.');
      navigate('/notice/box');
    } else {
      window.alert('승인요청 전송에 실패했습니다. (서버 연결 확인)');
    }
  };

  return (
    <div className="page-content">
      <FormTable
        title="문서 정보"
        fields={[
          [
            { label: '통지 종류', required: true, value: <FormSelect value={templateType} onChange={handleTemplateChange} options={TEMPLATE_TYPE_OPTIONS} width={160} /> },
            { label: '이행 기한', value: <FormDate value={dueDate} onChange={setDueDate} /> },
          ],
          [
            { label: '제목', required: true, span: 3, value: <FormInput value={title} onChange={setTitle} width={400} /> },
          ],
        ]}
      />

      <div className="form-stack mt-2">
        <FormTable
          title="수신인"
          fields={[
            [
              { label: '성명', required: true, value: <FormInput value={receiver.name} onChange={(v) => setReceiverField('name', v)} width={140} /> },
              { label: '소속', value: <FormInput value={receiver.orgName} onChange={(v) => setReceiverField('orgName', v)} width={160} /> },
            ],
            [
              { label: '우편번호', value: <FormInput value={receiver.zipCode} onChange={(v) => setReceiverField('zipCode', v)} width={100} /> },
              { label: '연락처', value: <FormInput value={receiver.phone} onChange={(v) => setReceiverField('phone', v)} type="tel" width={160} /> },
            ],
            [
              { label: '주소', span: 3, value: <FormInput value={receiver.address} onChange={(v) => setReceiverField('address', v)} width={400} /> },
            ],
          ]}
        />

        <FormTable
          title="발신인"
          fields={[
            [
              { label: '성명/기관', required: true, value: <FormInput value={sender.name} onChange={(v) => setSenderField('name', v)} width={140} /> },
              { label: '소속', value: <FormInput value={sender.orgName} onChange={(v) => setSenderField('orgName', v)} width={160} /> },
            ],
            [
              { label: '연락처', value: <FormInput value={sender.phone} onChange={(v) => setSenderField('phone', v)} type="tel" width={160} /> },
              { label: '우편번호', value: <FormInput value={sender.zipCode} onChange={(v) => setSenderField('zipCode', v)} width={100} /> },
            ],
            [
              { label: '주소', span: 3, value: <FormInput value={sender.address} onChange={(v) => setSenderField('address', v)} width={400} /> },
            ],
          ]}
        />

        <FormTable
          title="청구 및 본문"
          fields={[
            [
              {
                label: '청구금액',
                span: 3,
                value: (
                  <div>
                    <FormInput value={amountText ? withComma(amount) : ''} onChange={setAmountText} width={200} placeholder="숫자만 입력" />
                    {amount > 0 && (
                      <div className="notice-amount-hint">
                        <strong>{amountFormatted}</strong>
                      </div>
                    )}
                  </div>
                ),
              },
            ],
            [
              { label: '본문', span: 3, value: <FormTextarea value={body} onChange={setBody} rows={10} width={400} placeholder="통지 본문 (치환 토큰: {수신인} {발신인} {청구금액} {기한})" /> },
            ],
            [
              {
                label: '엑셀 별첨',
                span: 3,
                value: (
                  <div className="gw-attach">
                    <button type="button" className="btn btn-sm btn-outline-primary" onClick={() => fileRef.current?.click()}>
                      <PaperclipIcon size={14} /> 파일 선택
                    </button>
                    <input ref={fileRef} type="file" multiple accept=".xlsx,.xls,.csv" className="notice-file-input" onChange={handleFilePick} />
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

        <FormTable
          title="결재선"
          fields={[
            [
              { label: '결재선', required: true, span: 3, value: <ApprovalLineEditor value={line} onChange={setLine} /> },
            ],
          ]}
        />

        {showPreview && (
          <div>
            <div className="section-title">공문 미리보기</div>
            <div className="notice-doc-wrap">
              <div className="notice-doc">
                <h1 className="notice-doc-title">{title || '내용증명'}</h1>

                <div className="notice-doc-party">
                  <div className="notice-doc-party-h">발 신(청구인)</div>
                  <table className="notice-doc-tbl"><tbody>
                    <tr><th>성 명</th><td>{sender.name || '________'}{sender.orgName ? ` (${sender.orgName})` : ''}</td></tr>
                    <tr><th>주 소</th><td>{sender.address || '________'}</td></tr>
                  </tbody></table>
                </div>

                <div className="notice-doc-party">
                  <div className="notice-doc-party-h">수 신(피청구인)</div>
                  <table className="notice-doc-tbl"><tbody>
                    <tr><th>성 명</th><td>{receiver.name || '________'}{receiver.orgName ? ` (${receiver.orgName})` : ''}</td></tr>
                    <tr><th>주 소</th><td>{receiver.address || '________'}</td></tr>
                  </tbody></table>
                </div>

                <div className="notice-doc-subject">제 : {title || '________'}</div>

                <div className="notice-doc-body">{filledBody}</div>

                {amount > 0 && (
                  <>
                    <div className="notice-doc-amount-label">귀하의 현 채무는 아래와 같습니다.</div>
                    <table className="notice-doc-amount"><tbody>
                      <tr>
                        <th>원 금</th><td>₩ {withComma(amount)}</td>
                        <th>이 자</th><td>₩ {withComma(0)}</td>
                        <th>합 계</th><td>₩ {withComma(amount)}</td>
                      </tr>
                    </tbody></table>
                  </>
                )}

                {attachments.length > 0 && (
                  <div className="notice-doc-attach">※ 별첨 : {attachments.map((a) => a.fileName).join(', ')}</div>
                )}

                <div className="notice-doc-date">
                  {(() => {
                    const d = new Date();
                    return `${d.getFullYear()}년 ${String(d.getMonth() + 1).padStart(2, '0')}월 ${String(d.getDate()).padStart(2, '0')}일`;
                  })()}
                </div>

                <div className="notice-doc-sign">
                  <div>위 청구인&nbsp;&nbsp;{sender.name || '________'} (인)</div>
                  <div>피 청구인&nbsp;&nbsp;{receiver.name || '________'} 귀하</div>
                </div>
              </div>
            </div>
          </div>
        )}
      </div>

      <div className="page-actions-center mt-2">
        <button type="button" className="btn btn-outline-secondary" disabled={loading} onClick={() => navigate('/notice/box')}>
          취소
        </button>
        <button type="button" className="btn btn-outline-primary" onClick={() => setShowPreview((v) => !v)}>
          {showPreview ? '미리보기 닫기' : 'PDF 미리보기'}
        </button>
        <button type="button" className="btn btn-outline-primary" disabled={loading} onClick={handleSaveDraft}>
          임시저장
        </button>
        <button type="button" className="btn btn-primary" disabled={loading} onClick={handleSubmit}>
          승인요청 전송
        </button>
      </div>
    </div>
  );
}
