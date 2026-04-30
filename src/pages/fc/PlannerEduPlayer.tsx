import { useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';

/* ── Types ── */
interface PlaylistItem {
  id: number;
  title: string;
  duration: string;
  completed: boolean;
}

const PLAYLIST: PlaylistItem[] = [
  { id: 1, title: '1강. 보험 영업의 이해', duration: '45:00', completed: true },
  { id: 2, title: '2강. 고객 발굴 전략', duration: '50:00', completed: true },
  { id: 3, title: '3강. 첫 미팅 스크립트', duration: '55:00', completed: false },
  { id: 4, title: '4강. 니즈 파악 기법', duration: '40:00', completed: false },
  { id: 5, title: '5강. 상품 추천 전략', duration: '60:00', completed: false },
  { id: 6, title: '6강. 클로징 테크닉', duration: '50:00', completed: false },
  { id: 7, title: '7강. 사후 관리와 리퍼럴', duration: '45:00', completed: false },
  { id: 8, title: '8강. 종합 실전 연습', duration: '45:00', completed: false },
];

export default function PlannerEduPlayer() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const [currentLecture, setCurrentLecture] = useState(3);
  const [showReviewModal, setShowReviewModal] = useState(false);
  const [reviewText, setReviewText] = useState('');
  const [reviewRating, setReviewRating] = useState(5);

  const current = PLAYLIST.find((p) => p.id === currentLecture);

  return (
    <div className="fcep-page">
      {/* 비디오 영역 */}
      <div className="fcep-main">
        <div className="fcep-video-area">
          <div className="fcep-video-placeholder">
            <span className="material-symbols-rounded" style={{ fontSize: 64, color: 'rgba(255,255,255,0.3)' }}>
              play_circle
            </span>
            <p style={{ color: 'rgba(255,255,255,0.5)', marginTop: 12, fontSize: 14 }}>
              {current?.title || '강의 영상'}
            </p>
          </div>
        </div>

        {/* 영상 하단 정보 */}
        <div className="fcep-info">
          <div className="fcep-info-top">
            <button className="fcnd-back-btn" onClick={() => navigate(`/planner/education/${id}`)}>
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                <polyline points="15 18 9 12 15 6" />
              </svg>
              강의 상세로
            </button>
            <button className="fcep-review-btn" onClick={() => setShowReviewModal(true)}>
              <span className="material-symbols-rounded" style={{ fontSize: 16 }}>rate_review</span>
              수강 후기 작성
            </button>
          </div>
          <h2 className="fcep-lecture-title">{current?.title}</h2>
          <p className="fcep-lecture-desc">보험 영업 첫걸음: 마인드셋과 기본기 - {current?.title}</p>
        </div>
      </div>

      {/* 플레이리스트 사이드 */}
      <div className="fcep-sidebar">
        <h3 className="fcep-sidebar-title">커리큘럼</h3>
        <div className="fcep-playlist">
          {PLAYLIST.map((item) => (
            <button
              key={item.id}
              className={`fcep-pl-item${item.id === currentLecture ? ' active' : ''}${item.completed ? ' completed' : ''}`}
              onClick={() => setCurrentLecture(item.id)}
            >
              <span className="material-symbols-rounded fcep-pl-icon">
                {item.completed ? 'check_circle' : item.id === currentLecture ? 'play_circle' : 'radio_button_unchecked'}
              </span>
              <div className="fcep-pl-info">
                <span className="fcep-pl-title">{item.title}</span>
                <span className="fcep-pl-dur">{item.duration}</span>
              </div>
            </button>
          ))}
        </div>
      </div>

      {/* 수강 후기 모달 */}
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
                      <svg width="20" height="20" viewBox="0 0 24 24" fill={i < reviewRating ? '#f59e0b' : 'none'} stroke="#f59e0b" strokeWidth="2">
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
                onClick={() => { alert('후기가 등록되었습니다.'); setShowReviewModal(false); setReviewText(''); }}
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
