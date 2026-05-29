import { useEffect, useRef, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import MuxPlayer from '@mux/mux-player-react';
import { plannerApi } from '../../api/100_planner';
import type { PlannerEducationLessonProgress } from '../../types';

/**
 * 강의 플레이어. URL: /planner/education/{productId}/play?purchaseId={purchaseId}
 *
 * 데이터:
 * - lessons + 진도: GET /fc/education/purchases/{purchaseId}/lessons
 * - 영상: Mux Player (muxPlaybackId 사용)
 * - 진도 update: PATCH /fc/education/purchases/{purchaseId}/lessons/{lessonId}
 *     body 두 모드 — { completed: true/false } (수동 토글) 또는 { positionSeconds, durationSeconds } (tick).
 *     서버가 maxReachedSeconds = max(기존, position) 으로 누적 → 진도율 monotonic 보장.
 *     90% 도달 시 서버에서 자동 completed 처리.
 *
 * tick 정책: 10초마다 1회 PATCH. 강 전환·언마운트·페이지 hide 시 flush 1회 추가.
 */
const TICK_INTERVAL_MS = 10000;

export default function PlannerEduPlayer() {
  const [params] = useSearchParams();
  const purchaseIdParam = params.get('purchaseId');
  const purchaseId = purchaseIdParam ? Number(purchaseIdParam) : null;
  const navigate = useNavigate();

  const [lessons, setLessons] = useState<PlannerEducationLessonProgress[]>([]);
  const [currentLessonId, setCurrentLessonId] = useState<number | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const playerRef = useRef<HTMLElement | null>(null);
  const lastSavedPositionRef = useRef<number>(-1);

  useEffect(() => {
    if (!purchaseId) {
      setError('purchaseId 가 필요합니다. 강의실에서 다시 진입해주세요.');
      setLoading(false);
      return;
    }
    plannerApi.education.purchaseLessons(purchaseId)
      .then((res) => {
        setLessons(res.data);
        // 자동 선택 우선순위:
        // 1. 가장 최근 학습한 강 (lastWatchedAt 가장 큰 강)
        // 2. 첫 미완료 강
        // 3. 첫 강
        const watched = res.data.filter((l) => l.lastWatchedAt);
        const mostRecent = watched.length > 0
          ? watched.reduce((a, b) => ((b.lastWatchedAt ?? '') > (a.lastWatchedAt ?? '') ? b : a))
          : null;
        const firstIncomplete = res.data.find((l) => !l.completed);
        const target = mostRecent ?? firstIncomplete ?? (res.data.length > 0 ? res.data[0] : null);
        setCurrentLessonId(target ? target.lessonId : null);
      })
      .catch((e) => setError(e instanceof Error ? e.message : '강의 정보 조회 실패'))
      .finally(() => setLoading(false));
  }, [purchaseId]);

  const current = lessons.find((l) => l.lessonId === currentLessonId);

  const toggleComplete = async (lessonId: number, completed: boolean) => {
    if (!purchaseId) return;
    try {
      await plannerApi.education.updateProgress(purchaseId, lessonId, { completed });
      setLessons((prev) => prev.map((l) =>
        l.lessonId === lessonId ? { ...l, completed, completedAt: completed ? new Date().toISOString() : null } : l
      ));
    } catch (e) {
      alert(e instanceof Error ? e.message : '진도 업데이트 실패');
    }
  };

  /** Player current time 읽어서 PATCH. 이전 저장값과 동일하면 skip. force=true 면 force. */
  const savePosition = (lessonId: number, force = false) => {
    if (!purchaseId) return;
    const el = playerRef.current as any;
    if (!el) return;
    const pos = Math.floor(el.currentTime ?? 0);
    const dur = Math.floor(el.duration ?? 0);
    if (!Number.isFinite(pos) || pos < 0) return;
    if (!force && pos === lastSavedPositionRef.current) return;
    lastSavedPositionRef.current = pos;
    plannerApi.education.updateProgress(purchaseId, lessonId, {
      positionSeconds: pos,
      durationSeconds: dur > 0 ? dur : undefined,
    }).then(() => {
      // 로컬 상태도 갱신 (maxReached/lastPosition + 자동완료 여부는 다음 listLessons 시 확정)
      setLessons((prev) => prev.map((l) => {
        if (l.lessonId !== lessonId) return l;
        const nextMax = Math.max(l.maxReachedSeconds ?? 0, pos);
        const denom = (l.videoDurationSeconds ?? dur) || 0;
        const autoCompleted = denom > 0 && nextMax / denom >= 0.9;
        return {
          ...l,
          maxReachedSeconds: nextMax,
          lastPositionSeconds: pos,
          videoDurationSeconds: l.videoDurationSeconds ?? (dur > 0 ? dur : null),
          completed: l.completed || autoCompleted,
        };
      }));
    }).catch(() => {});
  };

  // 강 전환 시: 마지막 저장값 reset (이전 강과 비교되지 않도록)
  useEffect(() => {
    lastSavedPositionRef.current = -1;
  }, [currentLessonId]);

  // 15초마다 tick 저장 + 페이지 hide 시 flush
  useEffect(() => {
    if (!currentLessonId) return;
    const lessonId = currentLessonId;
    const intervalId = window.setInterval(() => savePosition(lessonId), TICK_INTERVAL_MS);
    const onHide = () => { if (document.visibilityState === 'hidden') savePosition(lessonId, true); };
    const onPageHide = () => savePosition(lessonId, true);
    document.addEventListener('visibilitychange', onHide);
    window.addEventListener('pagehide', onPageHide);
    return () => {
      window.clearInterval(intervalId);
      document.removeEventListener('visibilitychange', onHide);
      window.removeEventListener('pagehide', onPageHide);
      // 언마운트 또는 강 전환 직전 flush
      savePosition(lessonId, true);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [currentLessonId, purchaseId]);

  return (
    <div className="fcep-page">
      {/* 비디오 영역 */}
      <div className="fcep-main">
        {/* 영상 상단 액션 바 */}
        <div className="fcep-info-top">
          <button
            type="button"
            className="fcep-back-icon-btn"
            aria-label="나의 강의실로"
            onClick={() => navigate('/planner/education/my-classroom')}
          >
            <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
              <path d="M20 11H7.83l5.59-5.59L12 4l-8 8 8 8 1.41-1.41L7.83 13H20v-2z" />
            </svg>
          </button>
          <span className="fcep-now-playing">
            {current ? `${current.sequence}강. ${current.title}` : '강의'}
          </span>
        </div>

        <div className="fcep-video-stage">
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
                key={current.lessonId}
                ref={(el: any) => { playerRef.current = el; }}
                streamType="on-demand"
                playbackId={current.muxPlaybackId}
                metadataVideoTitle={current.title}
                startTime={current.lastPositionSeconds && current.lastPositionSeconds > 0
                  ? current.lastPositionSeconds : undefined}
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
        </div>
      </div>

      {/* 플레이리스트 사이드 */}
      <div className="fcep-sidebar">
        <h3 className="fcep-sidebar-title">강의 목차</h3>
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

    </div>
  );
}
