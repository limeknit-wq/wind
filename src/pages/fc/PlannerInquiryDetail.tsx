import { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { ArrowLeftIcon, PenIcon, TrashIcon } from '../../components/shared/icons';
import { PlannerTopBar, FcModal } from '../../components/fc';
import { useAuth } from '../../contexts/AuthContext';
import { plannerApi } from '../../api/100_planner';
import type { PlannerInquiryDetail as InquiryDetailDto } from '../../types';

const INQUIRY_CATEGORIES = ['서비스', '계정 관리', 'DB', '주문/결제', '기타'] as const;

type ImageRef =
  | { kind: 'existing'; id: number; name: string; url: string | null }
  | { kind: 'new'; file: File };

/* ── ROOT Logo Icon (사이드바 상단 아이콘 로고 재사용) ── */
function RootLogoSmall() {
  return <img src="/logo_img.svg" alt="ROOT 로고" width={32} height={32} style={{ display: 'block' }} />;
}

/** 첨부파일 아이콘 (공지 상세와 동일). */
function PdfIconForFile() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" style={{ color: 'var(--text-muted)' }}>
      <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
      <polyline points="14 2 14 8 20 8" />
    </svg>
  );
}

function formatFileSize(bytes: number | null): string {
  if (bytes == null || bytes < 0) return '';
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

/** S3 presigned URL을 fetch → Blob URL로 다운로드. 다이얼로그 없이 즉시 다운로드. */
async function downloadViaFetch(url: string, filename: string) {
  const response = await fetch(url);
  if (!response.ok) throw new Error(`다운로드 실패 (${response.status})`);
  const blob = await response.blob();
  const blobUrl = URL.createObjectURL(blob);
  try {
    const a = document.createElement('a');
    a.href = blobUrl;
    a.download = filename;
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
  } finally {
    setTimeout(() => URL.revokeObjectURL(blobUrl), 1000);
  }
}

/** 작은 아이콘 버튼 (수정/삭제용). 투명 배경, hover 시 살짝 강조. */
const iconBtnStyle: React.CSSProperties = {
  background: 'transparent',
  border: '1px solid transparent',
  color: 'var(--text-muted)',
  cursor: 'pointer',
  padding: 6,
  borderRadius: 6,
  display: 'inline-flex',
  alignItems: 'center',
  justifyContent: 'center',
};

/* ── 본인 문의 수정 모달 (admin 답변 작성/수정 모달과 별개) ── */
function EditInquiryModal({
  open, onClose, current, onSaved,
}: {
  open: boolean;
  onClose: () => void;
  current: InquiryDetailDto;
  onSaved: () => void;
}) {
  const [category, setCategory] = useState(current.category);
  const [title, setTitle] = useState(current.title);
  const [content, setContent] = useState(current.content);
  const [images, setImages] = useState<ImageRef[]>([]);
  const [submitting, setSubmitting] = useState(false);

  useEffect(() => {
    if (open) {
      setCategory(current.category);
      setTitle(current.title);
      setContent(current.content);
      setImages(current.images.map((img) => ({ kind: 'existing' as const, id: img.id, name: img.name, url: img.url })));
    }
  }, [open, current]);

  const handleImageAdd = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files) {
      const arr = Array.from(e.target.files).map((file) => ({ kind: 'new' as const, file }));
      setImages((prev) => [...prev, ...arr]);
      e.target.value = '';
    }
  };
  const removeImage = (idx: number) => setImages((prev) => prev.filter((_, i) => i !== idx));

  const handleSave = async () => {
    if (!title.trim() || !content.trim()) {
      alert('제목과 내용을 입력해주세요.');
      return;
    }
    const existingImageIds = images.filter((i): i is Extract<ImageRef, { kind: 'existing' }> => i.kind === 'existing').map((i) => i.id);
    const newFiles = images.filter((i): i is Extract<ImageRef, { kind: 'new' }> => i.kind === 'new').map((i) => i.file);

    setSubmitting(true);
    try {
      await plannerApi.inquiry.update(current.id, {
        category, title: title.trim(), content, existingImageIds,
      }, newFiles);
      alert('수정되었습니다.');
      onSaved();
      onClose();
    } catch (err: any) {
      alert(err?.message || '수정에 실패했습니다.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <FcModal
      open={open}
      onClose={onClose}
      title="문의 수정"
      footer={
        <>
          <button className="fci-modal-cancel" onClick={onClose}>취소</button>
          <button className="fci-modal-submit" onClick={handleSave} disabled={submitting}>
            {submitting ? '저장 중...' : '저장'}
          </button>
        </>
      }
    >
      <div className="fci-modal-field">
        <label className="fci-modal-label">문의 유형</label>
        <select className="fci-modal-select" value={category} onChange={(e) => setCategory(e.target.value)}>
          {INQUIRY_CATEGORIES.map((c) => <option key={c} value={c}>{c}</option>)}
        </select>
      </div>
      <div className="fci-modal-field">
        <label className="fci-modal-label">제목</label>
        <input type="text" className="fci-modal-input" value={title} onChange={(e) => setTitle(e.target.value)} />
      </div>
      <div className="fci-modal-field">
        <label className="fci-modal-label">내용</label>
        <textarea className="fci-modal-textarea" value={content} onChange={(e) => setContent(e.target.value)} />
      </div>

      <div className="fci-modal-field">
        <label className="fci-modal-label">첨부파일</label>
        {images.length > 0 && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 6, marginBottom: 4 }}>
            {images.map((img, i) => {
              const name = img.kind === 'existing' ? img.name : img.file.name;
              return (
                <div key={i} style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '8px 10px', border: '1px solid #2c2d33', borderRadius: 6, background: '#0f0f19' }}>
                  <span style={{ color: 'var(--text-muted)', display: 'inline-flex' }}>
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
                      <polyline points="14 2 14 8 20 8" />
                    </svg>
                  </span>
                  <span style={{ flex: 1, fontSize: 14, color: '#ffffff', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{name}</span>
                  <button
                    type="button"
                    onClick={() => removeImage(i)}
                    aria-label="삭제"
                    style={{ background: 'transparent', border: 'none', color: 'var(--text-muted)', cursor: 'pointer', fontSize: 16, padding: 0, lineHeight: 1 }}
                  >
                    ×
                  </button>
                </div>
              );
            })}
          </div>
        )}
        <label style={{ display: 'inline-block', padding: '8px 14px', border: '1px dashed #626468', borderRadius: 6, color: 'var(--text-muted)', cursor: 'pointer', fontSize: 13, alignSelf: 'flex-start' }}>
          + 파일 첨부
          <input type="file" multiple hidden onChange={handleImageAdd} />
        </label>
      </div>
    </FcModal>
  );
}

/* ── 답변 작성/수정 모달 (admin only) ── */
function ReplyModal({
  open, onClose, inquiryId, initialContent, onSaved,
}: {
  open: boolean;
  onClose: () => void;
  inquiryId: number;
  initialContent: string;  // 빈 문자열이면 새 작성, 있으면 수정
  onSaved: () => void;
}) {
  const [content, setContent] = useState(initialContent);
  const [submitting, setSubmitting] = useState(false);
  const isEdit = initialContent.length > 0;

  useEffect(() => {
    if (open) setContent(initialContent);
  }, [open, initialContent]);

  const handleSave = async () => {
    if (!content.trim()) {
      alert('답변 내용을 입력해주세요.');
      return;
    }
    setSubmitting(true);
    try {
      if (isEdit) {
        await plannerApi.inquiry.updateReply(inquiryId, { content });
      } else {
        await plannerApi.inquiry.createReply(inquiryId, { content });
      }
      alert(isEdit ? '답변이 수정되었습니다.' : '답변이 등록되었습니다.');
      onSaved();
      onClose();
    } catch (err: any) {
      alert(err?.message || '저장에 실패했습니다.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <FcModal
      open={open}
      onClose={onClose}
      title={isEdit ? '답변 수정' : '답변 작성'}
      footer={
        <>
          <button className="fci-modal-cancel" onClick={onClose}>취소</button>
          <button className="fci-modal-submit" onClick={handleSave} disabled={submitting}>
            {submitting ? '저장 중...' : '저장'}
          </button>
        </>
      }
    >
      <div className="fci-modal-field">
        <textarea
          className="fci-modal-textarea"
          placeholder="답변 내용을 입력해주세요."
          value={content}
          onChange={(e) => setContent(e.target.value)}
        />
      </div>
    </FcModal>
  );
}

/* ── Main ── */
export default function PlannerInquiryDetail() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const inquiryId = Number(id);
  const { user } = useAuth();
  const isAdmin = user?.authority === 'FC_ADMIN';

  const [inquiry, setInquiry] = useState<InquiryDetailDto | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);
  const [reloadKey, setReloadKey] = useState(0);

  const [editOpen, setEditOpen] = useState(false);
  const [replyOpen, setReplyOpen] = useState(false);

  useEffect(() => {
    let cancelled = false;
    if (!Number.isFinite(inquiryId)) {
      setErrorMessage('잘못된 문의 ID입니다.');
      setIsLoading(false);
      return;
    }
    setIsLoading(true);
    setErrorMessage(null);
    plannerApi.inquiry.getDetail(inquiryId)
      .then((res) => {
        if (cancelled) return;
        setInquiry(res.data);
      })
      .catch((err) => {
        if (cancelled) return;
        const status = err?.response?.status;
        if (status === 404) setErrorMessage('존재하지 않는 문의입니다.');
        else setErrorMessage(err?.message || '불러올 수 없습니다.');
      })
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });
    return () => { cancelled = true; };
  }, [inquiryId, reloadKey]);

  const handleDelete = async () => {
    if (!window.confirm('정말 삭제하시겠습니까?')) return;
    try {
      await plannerApi.inquiry.remove(inquiryId);
      alert('문의가 삭제되었습니다.');
      navigate('/planner/inquiry');
    } catch (err: any) {
      alert(err?.message || '삭제에 실패했습니다.');
    }
  };

  const handleDeleteReply = async () => {
    if (!window.confirm('답변을 삭제하시겠습니까?')) return;
    try {
      await plannerApi.inquiry.deleteReply(inquiryId);
      alert('답변이 삭제되었습니다.');
      setReloadKey((k) => k + 1);
    } catch (err: any) {
      alert(err?.message || '삭제에 실패했습니다.');
    }
  };

  if (isLoading) {
    return (
      <div className="fcn-page">
        <div className="fcn-content" style={{ padding: 40, textAlign: 'center', color: 'var(--text-muted)' }}>불러오는 중...</div>
      </div>
    );
  }

  if (errorMessage || !inquiry) {
    return (
      <div className="fcn-page">
        <div className="fcn-content" style={{ padding: 40, textAlign: 'center', color: 'var(--text-muted)' }}>
          {errorMessage ?? '존재하지 않는 문의입니다.'}
        </div>
      </div>
    );
  }

  return (
    <div className="fcn-page">
      <button className="fcn-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>

      <EditInquiryModal
        open={editOpen}
        onClose={() => setEditOpen(false)}
        current={inquiry}
        onSaved={() => setReloadKey((k) => k + 1)}
      />
      <ReplyModal
        open={replyOpen}
        onClose={() => setReplyOpen(false)}
        inquiryId={inquiryId}
        initialContent={inquiry.reply?.content ?? ''}
        onSaved={() => setReloadKey((k) => k + 1)}
      />

      <PlannerTopBar
        breadcrumb={[
          { label: '공지사항 & 1:1 문의', onClick: () => navigate('/planner/notice') },
          { label: '1 : 1 문의', onClick: () => navigate('/planner/inquiry') },
          { label: '문의 상세' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcn-content">
        {/* 상단: 뒤로가기 + (관리자/본인) 액션 */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16, flexWrap: 'wrap', gap: 12 }}>
          <div className="fcid-back" style={{ margin: 0 }} onClick={() => navigate('/planner/inquiry')}>
            <span className="fcid-back-icon"><ArrowLeftIcon /></span>
            <span className="fcid-back-text">뒤로 가기</span>
          </div>
          <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
            {inquiry.isMine && (
              <>
                <button
                  type="button"
                  onClick={() => setEditOpen(true)}
                  title="수정"
                  aria-label="수정"
                  style={iconBtnStyle}
                >
                  <PenIcon size={18} />
                </button>
                <button
                  type="button"
                  onClick={handleDelete}
                  title="삭제"
                  aria-label="삭제"
                  style={iconBtnStyle}
                >
                  <TrashIcon size={18} />
                </button>
              </>
            )}
            {isAdmin && !inquiry.reply && (
              <button
                type="button"
                className="fcn-register-btn"
                style={{ minWidth: 'auto' }}
                onClick={() => setReplyOpen(true)}
              >
                <span
                  className="fcn-register-btn-icon"
                  style={{ WebkitMaskImage: 'url(/header/plus_button.svg)', maskImage: 'url(/header/plus_button.svg)' }}
                />
                답변 작성
              </button>
            )}
          </div>
        </div>

        <div className="fcid-card">
          <div className="fcid-divider" />

          <div className="fcid-heading">
            <div className="fcid-title-row">
              <span className={`fcid-status-badge${inquiry.reply ? ' fcid-status-badge--done' : ''}`}>
                {inquiry.reply ? '답변완료' : '답변대기'}
              </span>
              <h2 className="fcid-title">{inquiry.title}</h2>
            </div>
            <div className="fcid-meta">
              <span className="fcid-meta-label">문의유형</span>
              <span className="fcid-meta-value">{inquiry.category}</span>
              <span className="fcid-meta-sep">|</span>
              <span className="fcid-meta-label">작성자</span>
              <span className="fcid-meta-value">{inquiry.author}</span>
              <span className="fcid-meta-sep">|</span>
              <span className="fcid-meta-label">작성일</span>
              <span className="fcid-meta-value">{inquiry.date}</span>
            </div>
          </div>

          <div className="fcid-divider" />

          <div className={`fcid-body${inquiry.images.length === 0 && !inquiry.reply ? ' fcid-body--last' : ''}`}>
            {inquiry.content.split('\n').map((line, i) => (
              <p key={i} className="fcid-line">{line || '\u00A0'}</p>
            ))}
          </div>

          {inquiry.images.length > 0 && (
            <>
              <div className="fcid-divider" />
              <div className="fcnd-files">
                <span className="fcnd-files-label">첨부파일</span>
                <div className="fcnd-files-list">
                  {inquiry.images.map((file) => (
                    <a
                      key={file.id}
                      className="fcnd-file-item"
                      href="#"
                      onClick={async (e) => {
                        e.preventDefault();
                        try {
                          const res = await plannerApi.inquiry.fileDownload(inquiryId, file.id);
                          await downloadViaFetch(res.data.url, file.name);
                        } catch (err: any) {
                          alert(err?.message || '다운로드에 실패했습니다.');
                        }
                      }}
                    >
                      <PdfIconForFile />
                      <span>{file.name}</span>
                      {file.size != null && (
                        <span style={{ fontSize: 14, fontWeight: 400, color: '#ffffff', marginLeft: 8 }}>
                          ({formatFileSize(file.size)})
                        </span>
                      )}
                    </a>
                  ))}
                  {inquiry.images.length > 1 && (
                    <button
                      type="button"
                      style={{ alignSelf: 'flex-start', padding: '6px 14px', borderRadius: 6, background: 'var(--accent)', color: 'var(--text-on-accent)', border: 'none', cursor: 'pointer', fontSize: 13, fontWeight: 600, marginTop: 8 }}
                      onClick={async () => {
                        try {
                          const res = await plannerApi.inquiry.fileDownloadAll(inquiryId);
                          const blob = res.data instanceof Blob ? res.data : new Blob([res.data], { type: 'application/zip' });
                          const blobUrl = URL.createObjectURL(blob);
                          const a = document.createElement('a');
                          a.href = blobUrl;
                          a.download = `${inquiry.title}.zip`;
                          document.body.appendChild(a);
                          a.click();
                          document.body.removeChild(a);
                          setTimeout(() => URL.revokeObjectURL(blobUrl), 1000);
                        } catch (err: any) {
                          alert(err?.message || '전체 다운로드에 실패했습니다.');
                        }
                      }}
                    >
                      전체 다운로드 (zip)
                    </button>
                  )}
                </div>
              </div>
            </>
          )}

          {inquiry.reply && <div className="fcid-divider" />}

          {inquiry.reply ? (
            <>
              <div className="fcid-answer">
                <div className="fcid-answer-info">
                  <RootLogoSmall />
                  <div className="fcid-answer-meta">
                    <span className="fcid-answer-author">{inquiry.reply.replier}</span>
                    <span className="fcid-answer-time">{inquiry.reply.date}</span>
                  </div>
                </div>
                <div className="fcid-answer-body">
                  {inquiry.reply.content.split('\n').map((line, i) => (
                    <p key={i} className="fcid-line">{line || '\u00A0'}</p>
                  ))}
                </div>
                {isAdmin && (
                  <div style={{ display: 'flex', gap: 4, justifyContent: 'flex-end', marginTop: 12 }}>
                    <button type="button" onClick={() => setReplyOpen(true)} title="답변 수정" aria-label="답변 수정" style={iconBtnStyle}>
                      <PenIcon size={18} />
                    </button>
                    <button type="button" onClick={handleDeleteReply} title="답변 삭제" aria-label="답변 삭제" style={iconBtnStyle}>
                      <TrashIcon size={18} />
                    </button>
                  </div>
                )}
              </div>
              <div className="fcid-divider" />
            </>
          ) : null}
        </div>

        {/* 카드 아래 구분선 (본문/답변 끝과 이전·다음글 사이) — 공지 상세와 동일 패턴 */}
        <div className="fcid-divider" />

        {/* Prev / Next Navigation — 다음글이 위, 이전글이 아래 (공지 상세와 동일 패턴) */}
        <div className="fcnd-nav">
          {inquiry.next ? (
            <div className="fcnd-nav-row fcnd-nav-row--next" onClick={() => navigate(`/planner/inquiry/${inquiry.next!.id}`)}>
              <span className="fcnd-nav-label">다음글</span>
              <span className="fcnd-nav-sep">|</span>
              <span className="fcnd-nav-title">{inquiry.next.title}</span>
            </div>
          ) : (
            <div className="fcnd-nav-row fcnd-nav-row--empty" />
          )}
          {inquiry.prev ? (
            <div className="fcnd-nav-row fcnd-nav-row--prev" onClick={() => navigate(`/planner/inquiry/${inquiry.prev!.id}`)}>
              <span className="fcnd-nav-label">이전글</span>
              <span className="fcnd-nav-sep">|</span>
              <span className="fcnd-nav-title">{inquiry.prev.title}</span>
            </div>
          ) : (
            <div className="fcnd-nav-row fcnd-nav-row--empty" />
          )}
        </div>

        {/* 전체 목록 보기 */}
        <div className="fcnd-back-to-list">
          <button className="fcnd-list-btn" onClick={() => navigate('/planner/inquiry')}>
            전체 목록 보기
          </button>
        </div>
      </div>
    </div>
  );
}
