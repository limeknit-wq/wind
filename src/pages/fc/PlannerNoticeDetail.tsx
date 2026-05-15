import { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import DOMPurify from 'dompurify';
import { PlannerTopBar } from '../../components/fc';
import { ArrowLeftIcon, PenIcon, TrashIcon } from '../../components/shared/icons';
import { useAuth } from '../../contexts/AuthContext';
import { plannerApi } from '../../api/100_planner';
import type { PlannerNoticeDetail as NoticeDetailDto } from '../../types';

/* ── Icon ── */
function PdfIcon() {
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

/** 작은 아이콘 버튼 (수정/삭제용). */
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

/**
 * S3 presigned URL을 fetch로 받아 Blob URL로 다운로드.
 * Blob URL은 same-origin이라 브라우저의 cross-origin 다운로드 권한 다이얼로그가 안 뜸.
 */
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

/** zip Blob을 그대로 다운로드 (전체 다운로드용). */
function downloadBlob(blob: Blob, filename: string) {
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

export default function PlannerNoticeDetail() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const noticeId = Number(id);
  const { user } = useAuth();
  const isAdmin = user?.authority === 'FC_ADMIN';

  const [notice, setNotice] = useState<NoticeDetailDto | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [notFound, setNotFound] = useState(false);
  const [deleting, setDeleting] = useState(false);

  useEffect(() => {
    let cancelled = false;
    if (!Number.isFinite(noticeId)) {
      setNotFound(true);
      setIsLoading(false);
      return;
    }
    setIsLoading(true);
    setNotFound(false);
    plannerApi.notice.getDetail(noticeId)
      .then((res) => {
        if (cancelled) return;
        setNotice(res.data);
      })
      .catch((err) => {
        if (cancelled) return;
        const status = err?.response?.status;
        if (status === 404) {
          setNotFound(true);
        } else {
          console.error('공지 상세 조회 실패', err);
          setNotFound(true);
        }
      })
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });
    return () => { cancelled = true; };
  }, [noticeId]);

  if (isLoading) {
    return (
      <div className="fcn-page">
        <div className="fcn-content" style={{ padding: 40, textAlign: 'center', color: 'var(--text-muted)' }}>
          불러오는 중...
        </div>
      </div>
    );
  }

  if (notFound || !notice) {
    return (
      <div className="fcn-page">
        <div className="fcn-content" style={{ padding: 40, textAlign: 'center', color: 'var(--text-muted)' }}>
          존재하지 않는 공지사항입니다.
        </div>
      </div>
    );
  }

  return (
    <div className="fcn-page">
      {/* ── Chatbot FAB ── */}
      <button className="fcn-chatbot-fab" aria-label="챗봇 열기">
        <img src="/images/robot.png" alt="chatbot" />
      </button>

      {/* ── Top Header ── */}
      <PlannerTopBar
        breadcrumb={[
          { label: '공지사항 & 1:1 문의', onClick: () => navigate('/planner/notice') },
          { label: '공지사항', onClick: () => navigate('/planner/notice') },
          { label: '공지사항 상세' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      {/* ── Content ── */}
      <div className="fcn-content">
        {/* 상단: 뒤로가기 + admin이면 우측에 수정/삭제 아이콘 */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16, flexWrap: 'wrap', gap: 12 }}>
          <div className="fcid-back" style={{ margin: 0 }} onClick={() => navigate('/planner/notice')}>
            <span className="fcid-back-icon"><ArrowLeftIcon /></span>
            <span className="fcid-back-text">뒤로 가기</span>
          </div>
          {isAdmin && (
            <div style={{ display: 'flex', gap: 4 }}>
              <button
                type="button"
                onClick={() => navigate(`/planner/notice/write?edit=${noticeId}`)}
                title="수정"
                aria-label="수정"
                style={iconBtnStyle}
              >
                <PenIcon size={18} />
              </button>
              <button
                type="button"
                disabled={deleting}
                onClick={async () => {
                  if (!window.confirm('정말 삭제하시겠습니까?')) return;
                  setDeleting(true);
                  try {
                    await plannerApi.notice.remove(noticeId);
                    alert('공지사항이 삭제되었습니다.');
                    navigate('/planner/notice');
                  } catch (err: any) {
                    const status = err?.response?.status;
                    if (status === 403) alert('권한이 없습니다.');
                    else alert(err?.message || '삭제에 실패했습니다.');
                  } finally {
                    setDeleting(false);
                  }
                }}
                title="삭제"
                aria-label="삭제"
                style={iconBtnStyle}
              >
                <TrashIcon size={18} />
              </button>
            </div>
          )}
        </div>

        {/* Detail card */}
        <div className="fcnd-card">
          {/* 카드 첫 줄 구분선 (뒤로가기 row 바로 아래) */}
          <div className="fcid-divider" />

          {/* Header — 1:1 문의 상세와 동일 패턴 */}
          <div className="fcnd-header">
            <div className="fcid-title-row">
              {notice.badge && (
                <span className={`fcid-status-badge fcid-status-badge--${notice.badge}`}>
                  {notice.badgeLabel || (notice.badge === 'urgent' ? '중요' : '점검')}
                </span>
              )}
              <h2 className="fcnd-title" style={{ margin: 0 }}>{notice.title}</h2>
            </div>
            <div className="fcnd-meta">
              <span className="fcnd-meta-label">분류</span>
              <span>{notice.category}</span>
              <span className="fcnd-meta-sep">|</span>
              <span className="fcnd-meta-label">작성일</span>
              <span>{notice.date}</span>
              <span className="fcnd-meta-sep">|</span>
              <span className="fcnd-meta-label">작성자</span>
              <span>{notice.department}</span>
              <span className="fcnd-meta-sep">|</span>
              <span className="fcnd-meta-label">조회</span>
              <span>{notice.views.toLocaleString()}</span>
            </div>
          </div>

          {/* Body — TipTap HTML 출력. DOMPurify로 sanitize 후 렌더링 */}
          <div
            className={`fcnd-body fcnd-body--rich${notice.files && notice.files.length > 0 ? '' : ' fcnd-body--no-files'}`}
            dangerouslySetInnerHTML={{ __html: DOMPurify.sanitize(notice.content) }}
          />

          {/* Attached files */}
          {notice.files && notice.files.length > 0 && (
            <div className="fcnd-files">
              <span className="fcnd-files-label">첨부파일</span>
              <div className="fcnd-files-list">
                {notice.files.map((file, i) => (
                  <a
                    key={i}
                    className="fcnd-file-item"
                    href="#"
                    onClick={async (e) => {
                      e.preventDefault();
                      try {
                        const res = await plannerApi.notice.fileDownload(noticeId, file.id);
                        await downloadViaFetch(res.data.url, file.name);
                      } catch (err: any) {
                        alert(err?.message || '다운로드에 실패했습니다.');
                      }
                    }}
                  >
                    <PdfIcon />
                    <span>{file.name}</span>
                    {file.size != null && (
                      <span style={{ fontSize: 14, fontWeight: 400, color: '#ffffff', marginLeft: 8 }}>
                        ({formatFileSize(file.size)})
                      </span>
                    )}
                  </a>
                ))}
                {notice.files.length > 1 && (
                  <button
                    type="button"
                    style={{
                      alignSelf: 'flex-start',
                      padding: '6px 14px',
                      borderRadius: 6,
                      background: 'var(--accent)',
                      color: 'var(--text-on-accent)',
                      border: 'none',
                      cursor: 'pointer',
                      fontSize: 13,
                      fontWeight: 600,
                      marginTop: 8,
                    }}
                    onClick={async () => {
                      try {
                        const res = await plannerApi.notice.fileDownloadAll(noticeId);
                        const blob = res.data instanceof Blob ? res.data : new Blob([res.data], { type: 'application/zip' });
                        downloadBlob(blob, `${notice.title}.zip`);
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
          )}
        </div>

        {/* 카드 아래 구분선 (첨부파일/본문 끝과 이전·다음글 사이) */}
        <div className="fcid-divider" />

        {/* Prev / Next Navigation — 다음글이 위, 이전글이 아래(배경 강조) */}
        <div className="fcnd-nav">
          {notice.next ? (
            <div className="fcnd-nav-row fcnd-nav-row--next" onClick={() => navigate(`/planner/notice/${notice.next!.id}`)}>
              <span className="fcnd-nav-label">다음글</span>
              <span className="fcnd-nav-sep">|</span>
              <span className="fcnd-nav-title">{notice.next.title}</span>
            </div>
          ) : (
            <div className="fcnd-nav-row fcnd-nav-row--empty" />
          )}
          {notice.prev ? (
            <div className="fcnd-nav-row fcnd-nav-row--prev" onClick={() => navigate(`/planner/notice/${notice.prev!.id}`)}>
              <span className="fcnd-nav-label">이전글</span>
              <span className="fcnd-nav-sep">|</span>
              <span className="fcnd-nav-title">{notice.prev.title}</span>
            </div>
          ) : (
            <div className="fcnd-nav-row fcnd-nav-row--empty" />
          )}
        </div>

        {/* Back to list */}
        <div className="fcnd-back-to-list">
          <button className="fcnd-list-btn" onClick={() => navigate('/planner/notice')}>
            전체 목록 보기
          </button>
        </div>
      </div>
    </div>
  );
}
