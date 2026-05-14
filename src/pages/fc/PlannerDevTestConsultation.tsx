import { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar } from '../../components/fc';
import AddressSearchModal from '../../components/fc/maps/AddressSearchModal';
import WaypointList from '../../components/fc/maps/WaypointList';
import RouteResultModal from '../../components/fc/maps/RouteResultModal';
import {
  routeApi,
  type AddressItem,
  type Coord,
  type RouteOptimizeResult,
  type RouteWaypoint,
} from '../../api/planner_maps';

type ModalTarget = 'start' | 'end' | 'waypoint' | null;

interface PointInput extends Coord {
  label: string;
}

export default function PlannerDevTestConsultation() {
  const navigate = useNavigate();

  const [start, setStart] = useState<PointInput | null>(null);
  const [end, setEnd] = useState<PointInput | null>(null);
  const [waypoints, setWaypoints] = useState<RouteWaypoint[]>([]);
  const [stopoverMinutes, setStopoverMinutes] = useState(60);
  const [modal, setModal] = useState<ModalTarget>(null);

  const [optimizing, setOptimizing] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [result, setResult] = useState<RouteOptimizeResult | null>(null);
  const [resultOpen, setResultOpen] = useState(false);

  const orderById = useMemo(() => {
    const m: Record<string, number> = {};
    result?.orderedWaypoints?.forEach((w) => { m[w.id] = w.orderIndex; });
    return m;
  }, [result]);

  const canOptimize = !!start && waypoints.length > 0 && !optimizing;

  function handleAddress(target: ModalTarget, item: AddressItem) {
    if (item.lat == null || item.lng == null) return;
    if (target === 'start') {
      setStart({ lng: item.lng, lat: item.lat, label: item.roadAddr ?? '' });
    } else if (target === 'end') {
      setEnd({ lng: item.lng, lat: item.lat, label: item.roadAddr ?? '' });
      setResult(null);
    } else if (target === 'waypoint') {
      if (waypoints.length >= 20) {
        setError('경유지는 최대 20개까지 추가할 수 있습니다.');
        return;
      }
      const id = `w-${Date.now()}-${Math.floor(Math.random() * 1000)}`;
      const name = item.bdNm || item.roadAddr || '경유지';
      setWaypoints((prev) => [...prev, { id, name, lng: item.lng!, lat: item.lat! }]);
      setResult(null); // 입력 바뀌면 결과 무효화
    }
  }

  function removeWaypoint(id: string) {
    setWaypoints((prev) => prev.filter((w) => w.id !== id));
    setResult(null);
  }

  function renameWaypoint(id: string, name: string) {
    setWaypoints((prev) => prev.map((w) => (w.id === id ? { ...w, name } : w)));
  }

  async function handleOptimize() {
    if (!start) return;
    setOptimizing(true);
    setError(null);
    try {
      const res = await routeApi.optimize({
        start: { lng: start.lng, lat: start.lat },
        end: end ? { lng: end.lng, lat: end.lat } : undefined,
        waypoints,
        stopoverSeconds: Math.max(0, stopoverMinutes) * 60,
      });
      setResult(res);
      setResultOpen(true);
    } catch (e: any) {
      setError(e?.message ?? '경로 최적화 실패');
      setResult(null);
    } finally {
      setOptimizing(false);
    }
  }

  function handleReset() {
    setStart(null);
    setEnd(null);
    setWaypoints([]);
    setResult(null);
    setResultOpen(false);
    setError(null);
  }

  function fillSampleData() {
    setStart({
      lng: 126.9784,
      lat: 37.5666,
      label: '서울특별시 중구 세종대로 110 (서울시청)',
    });
    setEnd({
      lng: 127.0366,
      lat: 37.5000,
      label: '서울특별시 강남구 테헤란로 152 (강남파이낸스센터)',
    });
    setResult(null);
    setError(null);
    const sample: RouteWaypoint[] = [
      { id: 's1', name: '강남역',     lng: 127.0276, lat: 37.4979 },
      { id: 's2', name: '잠실역',     lng: 127.1000, lat: 37.5133 },
      { id: 's3', name: '광화문역',   lng: 126.9769, lat: 37.5715 },
      { id: 's4', name: '종로3가역',  lng: 126.9919, lat: 37.5710 },
      { id: 's5', name: '홍대입구역', lng: 126.9237, lat: 37.5566 },
      { id: 's6', name: '여의도역',   lng: 126.9244, lat: 37.5215 },
      { id: 's7', name: '용산역',     lng: 126.9657, lat: 37.5298 },
      { id: 's8', name: '영등포역',   lng: 126.9075, lat: 37.5152 },
    ];
    setWaypoints(sample);
  }

  return (
    <div className="fch-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '실험실', onClick: () => navigate('/planner/dev-test') },
          { label: '상담 경로 최적화' },
        ]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />
      <div className="fch-content">
        <div className="fch-page-header" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 16 }}>
          <div>
            <h1 className="fch-title">상담 경로 최적화</h1>
            <p className="fch-subtitle">
              출발지와 상담 주소들을 등록하면 T맵 경로 최적화로 가장 빠른 순서를 알려드립니다.
            </p>
          </div>
          <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
            {result && (
              <button type="button" style={accentOutlineBtn} onClick={() => setResultOpen(true)}>
                결과 다시 보기
              </button>
            )}
            <button type="button" style={primaryBtn(!canOptimize)} onClick={handleOptimize} disabled={!canOptimize}>
              {optimizing ? '계산 중...' : '경로 최적화'}
            </button>
            <button type="button" style={secondaryBtn} onClick={handleReset}>초기화</button>
            <button type="button" style={secondaryBtn} onClick={fillSampleData}>샘플 자동 입력</button>
          </div>
        </div>

        {/* 출발지·도착지 */}
        <section style={sectionStyle}>
          <h2 style={sectionTitleStyle}>출발지·도착지</h2>
          <div style={twoColStyle}>
            <PointCard
              label="출발지 (필수)"
              point={start}
              onClick={() => setModal('start')}
              onClear={() => { setStart(null); setResult(null); }}
            />
            <PointCard
              label="도착지 (선택)"
              point={end}
              onClick={() => setModal('end')}
              onClear={() => { setEnd(null); setResult(null); }}
            />
          </div>
        </section>

        {/* 옵션 */}
        <section style={sectionStyle}>
          <h2 style={sectionTitleStyle}>옵션</h2>
          <div style={twoColStyle}>
            <label style={fieldStyle}>
              <span style={fieldLabelStyle}>경유지당 체류시간 (분)</span>
              <input
                type="number"
                min={0}
                max={480}
                step={5}
                style={inputStyle}
                value={stopoverMinutes}
                onChange={(e) => setStopoverMinutes(Math.max(0, parseInt(e.target.value || '0', 10)))}
              />
            </label>
          </div>
          {error && <div style={errorTextStyle}>{error}</div>}
        </section>

        {/* 경유지 */}
        <section style={sectionStyleLast}>
          <div style={headerRowStyle}>
            <h2 style={sectionTitleStyle}>상담 주소 (경유지) — {waypoints.length} / 20</h2>
            <button
              type="button"
              style={primaryBtn(waypoints.length >= 20)}
              onClick={() => setModal('waypoint')}
              disabled={waypoints.length >= 20}
            >
              + 주소 추가
            </button>
          </div>
          <WaypointList
            waypoints={waypoints}
            onRemove={removeWaypoint}
            onRename={renameWaypoint}
            orderById={result ? orderById : undefined}
          />
        </section>

      </div>

      <AddressSearchModal
        open={modal !== null}
        onClose={() => setModal(null)}
        onSelect={(item) => handleAddress(modal, item)}
      />

      <RouteResultModal
        open={resultOpen}
        onClose={() => setResultOpen(false)}
        start={start}
        end={end}
        waypoints={waypoints}
        result={result}
      />
    </div>
  );
}

function PointCard({
  label, point, onClick, onClear, optionalHint,
}: {
  label: string;
  point: PointInput | null;
  onClick: () => void;
  onClear: () => void;
  optionalHint?: string;
}) {
  return (
    <div style={pointCardStyle}>
      <div style={pointLabelStyle}>{label}</div>
      {point ? (
        <>
          <div style={pointTextStyle}>{point.label || '(주소 미상)'}</div>
          <div style={pointCoordStyle}>{point.lat.toFixed(5)}, {point.lng.toFixed(5)}</div>
          <div style={{ display: 'flex', gap: 6, marginTop: 8 }}>
            <button type="button" style={smallBtn} onClick={onClick}>변경</button>
            <button type="button" style={smallBtn} onClick={onClear}>삭제</button>
          </div>
        </>
      ) : (
        <>
          {optionalHint && <div style={pointHintStyle}>{optionalHint}</div>}
          <button type="button" style={{ ...smallBtn, marginTop: 8 }} onClick={onClick}>주소 선택</button>
        </>
      )}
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

// ───────────── styles ─────────────

// 외부 카드 박스 제거 — 페이지 본문 흐름 + 섹션 사이 구분선
const sectionStyle: React.CSSProperties = {
  padding: '20px 0',
  borderBottom: '1px solid var(--border-primary)',
};
const sectionStyleLast: React.CSSProperties = {
  padding: '20px 0',
};
const sectionTitleStyle: React.CSSProperties = {
  fontSize: 16, fontWeight: 600, color: 'var(--text-primary)', marginBottom: 16,
};
const headerRowStyle: React.CSSProperties = {
  display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12,
};
const twoColStyle: React.CSSProperties = {
  display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(240px, 1fr))', gap: 12,
};
const fieldStyle: React.CSSProperties = { display: 'flex', flexDirection: 'column', gap: 6 };
const fieldLabelStyle: React.CSSProperties = { fontSize: 13, color: 'var(--text-secondary)' };
const inputStyle: React.CSSProperties = {
  height: 36, padding: '0 12px', fontSize: 14,
  background: 'var(--bg-input)', color: 'var(--text-primary)',
  border: '1px solid var(--border-input)', borderRadius: 6,
};
const pointCardStyle: React.CSSProperties = {
  padding: 14,
  background: 'var(--bg-secondary)',
  border: '1px solid var(--border-primary)',
  borderRadius: 8,
};
const pointLabelStyle: React.CSSProperties = {
  fontSize: 12, color: 'var(--text-secondary)', marginBottom: 6,
};
const pointTextStyle: React.CSSProperties = { fontSize: 14, color: 'var(--text-primary)' };
const pointCoordStyle: React.CSSProperties = { fontSize: 11, color: 'var(--text-muted)', marginTop: 2 };
const pointHintStyle: React.CSSProperties = { fontSize: 12, color: 'var(--text-muted)' };
const smallBtn: React.CSSProperties = {
  height: 30, padding: '0 12px', fontSize: 13,
  background: 'transparent', color: 'var(--text-secondary)',
  border: '1px solid var(--border-primary)', borderRadius: 6, cursor: 'pointer',
};
function primaryBtn(disabled: boolean): React.CSSProperties {
  return {
    height: 38, padding: '0 20px', fontSize: 14, fontWeight: 600,
    background: disabled ? 'var(--bg-tertiary)' : 'var(--accent)',
    color: disabled ? 'var(--text-muted)' : 'var(--text-on-accent)',
    border: 'none', borderRadius: 6, cursor: disabled ? 'not-allowed' : 'pointer',
  };
}
const secondaryBtn: React.CSSProperties = {
  height: 38, padding: '0 16px', fontSize: 14,
  background: 'transparent', color: 'var(--text-secondary)',
  border: '1px solid var(--border-primary)', borderRadius: 6, cursor: 'pointer',
};
const accentOutlineBtn: React.CSSProperties = {
  height: 38, padding: '0 16px', fontSize: 14, fontWeight: 600,
  background: 'transparent', color: 'var(--accent)',
  border: '1px solid var(--accent)', borderRadius: 6, cursor: 'pointer',
};
const errorTextStyle: React.CSSProperties = {
  marginTop: 12, padding: 10, fontSize: 13,
  color: 'var(--color-danger)', background: 'var(--bg-tertiary)',
  border: '1px solid var(--border-primary)', borderRadius: 6,
};
const summaryStyle: React.CSSProperties = {
  display: 'flex', gap: 24, padding: '12px 0', marginBottom: 12,
  borderBottom: '1px solid var(--border-primary)', fontSize: 14, color: 'var(--text-primary)',
};
const summaryLabel: React.CSSProperties = {
  fontSize: 12, color: 'var(--text-secondary)', marginRight: 8,
};
const orderListStyle: React.CSSProperties = {
  display: 'flex', flexDirection: 'column', gap: 8, listStyle: 'none', padding: 0, margin: 0,
};
const orderItemStyle: React.CSSProperties = {
  display: 'flex', alignItems: 'center', gap: 10, padding: '8px 12px',
  background: 'var(--bg-input)', borderRadius: 6,
};
const orderBadgeStyle: React.CSSProperties = {
  width: 24, height: 24, borderRadius: '50%', display: 'flex',
  alignItems: 'center', justifyContent: 'center',
  background: 'var(--accent)', color: 'var(--text-on-accent)',
  fontSize: 12, fontWeight: 600,
};
