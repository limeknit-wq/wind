import type { RouteWaypoint } from '../../../api/planner_maps';

interface Props {
  waypoints: RouteWaypoint[];
  onRemove: (id: string) => void;
  onRename?: (id: string, name: string) => void;
  /** 결과 순서가 있으면 순서 배지 표시 */
  orderById?: Record<string, number>;
}

export default function WaypointList({ waypoints, onRemove, onRename, orderById }: Props) {
  if (waypoints.length === 0) {
    return <div style={emptyStyle}>경유지가 없습니다. 주소 추가 버튼을 눌러 추가하세요.</div>;
  }
  return (
    <div style={listStyle}>
      {waypoints.map((w, i) => {
        const order = orderById?.[w.id];
        return (
          <div key={w.id} style={cardStyle}>
            <div style={badgeStyle(order)}>{order != null ? order + 1 : i + 1}</div>
            <div style={bodyStyle}>
              {onRename ? (
                <input
                  style={nameInputStyle}
                  value={w.name}
                  onChange={(e) => onRename(w.id, e.target.value)}
                  placeholder="고객명/메모"
                />
              ) : (
                <div style={nameStyle}>{w.name || '(이름 없음)'}</div>
              )}
              <div style={coordStyle}>{w.lat.toFixed(5)}, {w.lng.toFixed(5)}</div>
            </div>
            <button type="button" style={removeBtnStyle} onClick={() => onRemove(w.id)} aria-label="삭제">✕</button>
          </div>
        );
      })}
    </div>
  );
}

const listStyle: React.CSSProperties = { display: 'flex', flexDirection: 'column', gap: 8 };
const cardStyle: React.CSSProperties = {
  display: 'flex', alignItems: 'center', gap: 12, padding: '10px 12px',
  background: 'var(--bg-input)', border: '1px solid var(--border-input)', borderRadius: 8,
};
function badgeStyle(order: number | undefined): React.CSSProperties {
  return {
    width: 28, height: 28, borderRadius: '50%', display: 'flex',
    alignItems: 'center', justifyContent: 'center', fontSize: 13, fontWeight: 600,
    background: order != null ? 'var(--accent)' : 'var(--bg-tertiary)',
    color: order != null ? 'var(--text-on-accent)' : 'var(--text-secondary)',
  };
}
const bodyStyle: React.CSSProperties = { flex: 1, display: 'flex', flexDirection: 'column', gap: 2, minWidth: 0 };
const nameStyle: React.CSSProperties = { fontSize: 14, color: 'var(--text-primary)' };
const nameInputStyle: React.CSSProperties = {
  height: 28, padding: '0 8px', fontSize: 13,
  background: 'var(--bg-primary)', color: 'var(--text-primary)',
  border: '1px solid var(--border-input)', borderRadius: 4,
};
const coordStyle: React.CSSProperties = { fontSize: 11, color: 'var(--text-muted)' };
const removeBtnStyle: React.CSSProperties = {
  width: 28, height: 28, border: '1px solid var(--border-primary)', background: 'transparent',
  color: 'var(--text-secondary)', borderRadius: 4, cursor: 'pointer', fontSize: 12,
};
const emptyStyle: React.CSSProperties = {
  padding: '24px 12px', textAlign: 'center', color: 'var(--text-muted)', fontSize: 13,
  border: '1px dashed var(--border-primary)', borderRadius: 8,
};
