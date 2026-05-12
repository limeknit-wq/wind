import { useEffect, useRef, useState } from 'react';
import RouteMap from './RouteMap';
import type { Coord, RouteOptimizeResult, RouteWaypoint } from '../../../api/planner_maps';

interface Props {
  open: boolean;
  onClose: () => void;
  start: Coord | null;
  end: Coord | null;
  waypoints: RouteWaypoint[];
  result: RouteOptimizeResult | null;
}

/**
 * 최적화 결과 모달.
 * - 상단: 총 거리 / 총 소요시간 / 경유지 수
 * - 좌측: 순서 리스트
 * - 우측: 카카오 지도 (폴리라인 + 마커)
 */
export default function RouteResultModal({ open, onClose, start, end, waypoints, result }: Props) {
  const paneRef = useRef<HTMLDivElement>(null);
  const [paneHeight, setPaneHeight] = useState(0);

  // 우측 지도 영역의 실제 px 높이를 측정해 RouteMap 에 명시적으로 전달.
  // 카카오 지도는 초기화 시점에 컨테이너 px 크기를 읽어야 마커/폴리라인을 그림.
  useEffect(() => {
    if (!open || !paneRef.current) return;
    const el = paneRef.current;
    const obs = new ResizeObserver((entries) => {
      const h = entries[0].contentRect.height;
      if (h > 0) setPaneHeight(h);
    });
    obs.observe(el);
    return () => obs.disconnect();
  }, [open]);

  if (!open || !result) return null;
  return (
    <div style={overlayStyle} onClick={onClose}>
      <div style={modalStyle} onClick={(e) => e.stopPropagation()}>
        <div style={headerStyle}>
          <h2 style={titleStyle}>최적 경로</h2>
          <button type="button" style={closeBtnStyle} onClick={onClose} aria-label="닫기">✕</button>
        </div>

        <div style={summaryStyle}>
          <div style={summaryCell}>
            <div style={summaryLabel}>총 거리</div>
            <div style={summaryValue}>{(result.totalDistance / 1000).toFixed(1)} km</div>
          </div>
          <div style={summaryCell}>
            <div style={summaryLabel}>총 소요시간</div>
            <div style={summaryValue}>{formatDuration(result.totalTime)}</div>
          </div>
          <div style={summaryCell}>
            <div style={summaryLabel}>경유지</div>
            <div style={summaryValue}>{result.orderedWaypoints?.length ?? 0}곳</div>
          </div>
        </div>

        <div style={bodyStyle}>
          {/* 왼쪽 — 순서 리스트 */}
          <div style={leftPaneStyle}>
            <div style={listTitleStyle}>방문 순서</div>
            <ol style={orderListStyle}>
              {result.orderedWaypoints?.map((w) => (
                <li key={w.id} style={orderItemStyle}>
                  <span style={orderBadgeStyle}>{w.orderIndex + 1}</span>
                  <span style={orderNameStyle}>{w.name}</span>
                </li>
              ))}
            </ol>
          </div>

          {/* 오른쪽 — 지도 */}
          <div ref={paneRef} style={rightPaneStyle}>
            <RouteMap
              start={start}
              end={end}
              waypoints={waypoints}
              result={result}
              height={paneHeight || 500}
            />
          </div>
        </div>
      </div>
    </div>
  );
}

function formatDuration(sec: number): string {
  if (sec < 60) return `${sec}초`;
  const h = Math.floor(sec / 3600);
  const m = Math.round((sec % 3600) / 60);
  if (h > 0) return `${h}시간 ${m}분`;
  return `${m}분`;
}

const overlayStyle: React.CSSProperties = {
  position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.5)', zIndex: 1000,
  display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 24,
};
const modalStyle: React.CSSProperties = {
  width: '95%', maxWidth: 1200, height: '85vh', maxHeight: 820,
  background: 'var(--bg-primary)', border: '1px solid var(--border-primary)',
  borderRadius: 12, padding: 20,
  display: 'flex', flexDirection: 'column', gap: 16,
};
const headerStyle: React.CSSProperties = {
  display: 'flex', justifyContent: 'space-between', alignItems: 'center',
};
const titleStyle: React.CSSProperties = {
  fontSize: 18, fontWeight: 600, color: 'var(--text-primary)', margin: 0,
};
const closeBtnStyle: React.CSSProperties = {
  width: 32, height: 32, border: 'none', background: 'transparent',
  color: 'var(--text-secondary)', cursor: 'pointer', fontSize: 18,
};
const summaryStyle: React.CSSProperties = {
  display: 'flex', gap: 12, padding: 16,
  background: 'var(--bg-secondary)', border: '1px solid var(--border-primary)', borderRadius: 8,
};
const summaryCell: React.CSSProperties = {
  flex: 1, display: 'flex', flexDirection: 'column', gap: 4,
};
const summaryLabel: React.CSSProperties = {
  fontSize: 12, color: 'var(--text-secondary)',
};
const summaryValue: React.CSSProperties = {
  fontSize: 22, fontWeight: 700, color: 'var(--text-primary)',
};
const bodyStyle: React.CSSProperties = {
  flex: 1, minHeight: 0,
  display: 'flex', gap: 16,
};
const leftPaneStyle: React.CSSProperties = {
  width: 280, flexShrink: 0,
  display: 'flex', flexDirection: 'column', gap: 8, overflow: 'hidden',
};
const listTitleStyle: React.CSSProperties = {
  fontSize: 13, fontWeight: 600, color: 'var(--text-secondary)',
};
const orderListStyle: React.CSSProperties = {
  display: 'flex', flexDirection: 'column', gap: 6,
  listStyle: 'none', padding: 0, margin: 0, overflowY: 'auto',
};
const orderItemStyle: React.CSSProperties = {
  display: 'flex', alignItems: 'center', gap: 10, padding: '10px 12px',
  background: 'var(--bg-input)', border: '1px solid var(--border-input)', borderRadius: 6,
};
const orderBadgeStyle: React.CSSProperties = {
  width: 26, height: 26, borderRadius: '50%',
  display: 'flex', alignItems: 'center', justifyContent: 'center',
  background: 'var(--accent)', color: 'var(--text-on-accent)',
  fontSize: 12, fontWeight: 600, flexShrink: 0,
};
const orderNameStyle: React.CSSProperties = {
  fontSize: 14, color: 'var(--text-primary)',
  whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis',
};
const rightPaneStyle: React.CSSProperties = {
  flex: 1, minHeight: 0, overflow: 'hidden',
};
