import { useEffect, useState } from 'react';
import { useParams, useNavigate, useSearchParams } from 'react-router-dom';
import MuxPlayer from '@mux/mux-player-react';
import { plannerApi } from '../../api/100_planner';
import type { PlannerEducationLessonProgress } from '../../types';

/**
 * 강의 플레이어. URL: /planner/education/{productId}/play?purchaseId={purchaseId}
 *
 * 데이터:
 * - lessons + 진도: GET /fc/education/purchases/{purchaseId}/lessons
 * - 영상: Mux Player (muxPlaybackId 사용)
 * - 진도 update: PATCH /fc/education/purchases/{purchaseId}/lessons/{lessonId} {completed: true/false}
 */
export default function PlannerEduPlayer() {
  const { id } = useParams<{ id: string }>();
  const [params] = useSearchParams();
  const purchaseIdParam = params.get('purchaseId');
  const purchaseId = purchaseIdParam ? Number(purchaseIdParam) : null;
  const navigate = useNavigate();

  const [lessons, setLessons] = useState<PlannerEducationLessonProgress[]>([]);
  const [currentLessonId, setCurrentLessonId] = useState<number | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const [showReviewModal, setShowReviewModal] = useState(false);
  const [reviewText, setReviewText] = useState('');
  const [reviewRating, setReviewRating] = useState(5);

  useEffect(() => {
    if (!purchaseId) {
      setError('purchaseId 가 필요합니다. 강의실에서 다시 진입해주세요.');
      setLoading(false);
      return;
    }
    plannerApi.education.purchaseLessons(purchaseId)
      .then((res) => {
        setLessons(res.data);
        // 첫 미완료 또는 첫 강 자동 선택
        const firstIncomplete = res.data.find((l) => !l.completed);
        setCurrentLessonId(firstIncomplete ? firstIncomplete.lessonId
          : res.data.length > 0 ? res.data[0].lessonId : null);
      })
      .catch((e) => setError(e instanceof Error ? e.message : '강의 정보 조회 실패'))
      .finally(() => setLoading(false));
  }, [purchaseId]);

  const current = lessons.find((l) => l.lessonId === currentLessonId);

  const toggleComplete = async (lessonId: number, completed: boolean) => {
    if (!purchaseId) return;
    try {
      await plannerApi.education.updateProgress(purchaseId, lessonId, completed);
      setLessons((prev) => prev.map((l) =>
        l.lessonId === lessonId ? { ...l, completed, completedAt: completed ? new Date().toISOString() : null } : l
      ));
    } catch (e) {
      alert(e instanceof Error ? e.message : '진도 업데이트 실패');
    }
  };

  return (
    <div className="fcep-page">
      {/* 비디오 영역 */}
      <div className="fcep-main">
        <div className="fcep-video-area">
          {loading && (
            <div className="fcep-video-placeholder">
              <p style={{ color: 'var(--text-muted)' }}>강의 정보 불러오는 중...</p>
            </div>
          )}
          {!loading && error && (
            <div className="fcep-video-placeholder">
              <p style={{ color: 'var(--color-danger)' }}>{error}</p>
            </div>
          )}
          {!loading && !error && current && current.muxPlaybackId && (
            <MuxPlayer
              streamType="on-demand"
              playbackId={current.muxPlaybackId}
              metadataVideoTitle={current.title}
              style={{ width: '100%', height: '100%', aspectRatio: '16/9' }}
              onEnded={() => toggleComplete(current.lessonId, true)}
            />
          )}
          {!loading && !error && current && !current.muxPlaybackId && (
            <div className="fcep-video-placeholder">
              <p style={{ color: 'var(--text-muted)' }}>
                {current.muxStatus === 'preparing' ? '영상 준비 중입니다.' : '재생 가능한 영상이 없습니다.'}
              </p>
            </div>
          )}
        </div>

        {/* 영상 하단 정보 */}
        <div className="fcep-info">
          <div className="fcep-info-top">
            <button className="fcnd-back-btn" onClick={() => navigate(`/planner/education/${id}`)}>
              <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor">
                <path d="M15.41 16.59L10.83 12l4.58-4.59L14 6l-6 6 6 6 1.41-1.41z" />
              </svg>
              강의 상세로
            </button>
            {current && (
              <button
                className="fcep-review-btn"
                onClick={() => toggleComplete(current.lessonId, !current.completed)}
                style={{ marginRight: 'auto' }}
              >
                <span className="material-symbols-rounded" style={{ fontSize: 16 }}>
                  {current.completed ? 'check_circle' : 'radio_button_unchecked'}
                </span>
                {current.completed ? '완료됨 (다시 미완료로)' : '학습 완료 표시'}
              </button>
            )}
            <button className="fcep-review-btn" onClick={() => setShowReviewModal(true)}>
              <span className="material-symbols-rounded" style={{ fontSize: 16 }}>rate_review</span>
              수강 후기 작성
            </button>
          </div>
          <h2 className="fcep-lecture-title">{current?.title ?? '강의'}</h2>
          <p className="fcep-lecture-desc">{current ? `${current.duration} · ${current.sequence}강` : ''}</p>
        </div>
      </div>

      {/* 플레이리스트 사이드 */}
      <div className="fcep-sidebar">
        <h3 className="fcep-sidebar-title">커리큘럼</h3>
        <div className="fcep-playlist">
          {lessons.map((item) => (
            <button
              key={item.lessonId}
              className={`fcep-pl-item${item.lessonId === currentLessonId ? ' active' : ''}${item.completed ? ' completed' : ''}`}
              onClick={() => setCurrentLessonId(item.lessonId)}
            >
              <span className="material-symbols-rounded fcep-pl-icon">
                {item.completed ? 'check_circle' : item.lessonId === currentLessonId ? 'play_circle' : 'radio_button_unchecked'}
              </span>
              <div className="fcep-pl-info">
                <span className="fcep-pl-title">{item.sequence}강. {item.title}</span>
                <span className="fcep-pl-dur">{item.duration}</span>
              </div>
            </button>
          ))}
        </div>
      </div>

      {/* 수강 후기 모달 (mock — 향후 별도 작업) */}
      {showReviewModal && (
        <div className="fcep-modal-overlay" onClick={() => setShowReviewModal(false)}>
          <div className="fcep-modal" onClick={(e) => e.stopPropagation()}>
            <div className="fcep-modal-header">
              <h3>수강 후기 작성</h3>
              <button className="fcep-modal-close" onClick={() => setShowReviewModal(false)}>
                <span className="material-symbols-rounded">close</span>
              </button>
            </div>
            <div className="fcep-modal-body">
              <div className="fcep-rating-row">
                <span className="fcep-rating-label">평점</span>
                <div className="fcep-stars">
                  {Array.from({ length: 5 }, (_, i) => (
                    <button
                      key={i}
                      className={`fcep-star${i < reviewRating ? ' filled' : ''}`}
                      onClick={() => setReviewRating(i + 1)}
                    >
                      <svg width="20" height="20" viewBox="0 0 24 24" fill={i < reviewRating ? 'var(--color-warning)' : 'none'} stroke="var(--color-warning)" strokeWidth="2">
                        <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2" />
                      </svg>
                    </button>
                  ))}
                </div>
              </div>
              <textarea
                className="fcep-review-textarea"
                rows={5}
                placeholder="수강 후기를 작성해주세요..."
                value={reviewText}
                onChange={(e) => setReviewText(e.target.value)}
              />
            </div>
            <div className="fcep-modal-footer">
              <button className="fcnw-cancel-btn" onClick={() => setShowReviewModal(false)}>취소</button>
              <button
                className="fcnw-submit-btn"
                onClick={() => { alert('후기 기능은 준비 중입니다.'); setShowReviewModal(false); setReviewText(''); }}
              >
                등록
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
