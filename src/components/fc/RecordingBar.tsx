import { useNavigate } from 'react-router-dom';
import { MicIcon, StopCircleIcon, PauseIcon, PlayIcon, XIcon, SparklesIcon } from '../shared/icons';
import { recordingStore, useRecording, formatElapsed } from '../../store/recordingStore';

/**
 * 전역 상담 녹음 바 — PlannerLayout 에 상주.
 *
 * 어떤 화면에 있든 떠 있어, 녹음 중에도 페이지를 자유롭게 오가며 종료/일시정지가 가능하다.
 * 상태별로 표시가 달라진다: recording/paused(컨트롤) → finalizing(업로드) → done(음성탭 이동) / error.
 */
export default function RecordingBar() {
  const rec = useRecording();
  const navigate = useNavigate();

  if (rec.status === 'idle') return null;

  const isActive = rec.status === 'recording' || rec.status === 'paused';

  return (
    <div className="fc-recbar" role="status" aria-live="polite">
      {isActive && (
        <>
          <span className={`fc-recbar-dot${rec.status === 'recording' ? ' fc-recbar-dot--live' : ''}`} />
          <span className="fc-recbar-time">{formatElapsed(rec.elapsedSec)}</span>
          <span className="fc-recbar-label">
            <MicIcon size={14} />
            <span className="fc-recbar-name">{rec.target?.customerName ?? '고객'} 님 상담 녹음</span>
            {rec.status === 'paused' && <span className="fc-recbar-paused">일시정지</span>}
          </span>
          <div className="fc-recbar-actions">
            {rec.status === 'recording' ? (
              <button type="button" className="fc-recbar-btn" onClick={() => recordingStore.pause()}>
                <PauseIcon size={13} /> 일시정지
              </button>
            ) : (
              <button type="button" className="fc-recbar-btn" onClick={() => recordingStore.resume()}>
                <PlayIcon size={13} /> 재개
              </button>
            )}
            <button
              type="button"
              className="fc-recbar-btn fc-recbar-btn--stop"
              onClick={() => void recordingStore.stop()}
            >
              <StopCircleIcon size={14} /> 종료 · 분석
            </button>
          </div>
        </>
      )}

      {rec.status === 'finalizing' && (
        <>
          <span className="fc-recbar-spinner" />
          <span className="fc-recbar-label">
            <span className="fc-recbar-name">녹음 저장 중… 잠시만요</span>
          </span>
        </>
      )}

      {rec.status === 'done' && (
        <>
          <span className="fc-recbar-check">
            <SparklesIcon size={15} />
          </span>
          <span className="fc-recbar-label">
            <span className="fc-recbar-name">
              {rec.target?.customerName ?? '고객'} 님 상담 녹음 저장 완료 · AI 분석을 시작했어요
            </span>
          </span>
          <div className="fc-recbar-actions">
            <button
              type="button"
              className="fc-recbar-btn fc-recbar-btn--go"
              onClick={() => {
                const id = rec.result?.customerId;
                recordingStore.dismiss();
                if (id != null) navigate(`/planner/customers/${id}?tab=voice`);
              }}
            >
              음성 분석 보기
            </button>
            <button
              type="button"
              className="fc-recbar-icon-btn"
              aria-label="닫기"
              onClick={() => recordingStore.dismiss()}
            >
              <XIcon size={15} />
            </button>
          </div>
        </>
      )}

      {rec.status === 'error' && (
        <>
          <span className="fc-recbar-dot fc-recbar-dot--err" />
          <span className="fc-recbar-label">
            <span className="fc-recbar-name">{rec.errorMessage ?? '녹음 처리 중 오류가 발생했습니다.'}</span>
          </span>
          <div className="fc-recbar-actions">
            <button
              type="button"
              className="fc-recbar-icon-btn"
              aria-label="닫기"
              onClick={() => recordingStore.dismiss()}
            >
              <XIcon size={15} />
            </button>
          </div>
        </>
      )}
    </div>
  );
}
