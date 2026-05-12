import { useEffect, useRef, useState } from 'react';
import { loadKakaoMaps } from '../../../utils/kakaoMapLoader';
import type { Coord, RouteOptimizeResult, RouteWaypoint } from '../../../api/planner_maps';

interface Props {
  /** 출발지 좌표 (필수) */
  start?: Coord | null;
  /** 도착지 좌표 (선택) */
  end?: Coord | null;
  /** 입력된 경유지들 (최적화 이전 — 표시용) */
  waypoints: RouteWaypoint[];
  /** 최적화 결과 — 있으면 폴리라인 + 순서 배지 마커 */
  result?: RouteOptimizeResult | null;
  /** 지도 높이 — number(px) 또는 CSS string (기본 640) */
  height?: number | string;
}

/**
 * 카카오 지도 임베드.
 *  - start/end/waypoints 변경 → 마커 다시 그림 + fitBounds
 *  - result 변경 → 폴리라인 + 순서 배지 마커
 */
export default function RouteMap({ start, end, waypoints, result, height = 640 }: Props) {
  const containerRef = useRef<HTMLDivElement | null>(null);
  const mapRef = useRef<any>(null);
  const overlaysRef = useRef<any[]>([]);
  const [error, setError] = useState<string | null>(null);
  // map 생성 완료 신호 — 두 번째 useEffect 의 dep 으로 사용해 마커 그리기 한 번 트리거
  const [mapReady, setMapReady] = useState(false);

  // 초기 지도 생성
  useEffect(() => {
    let cancelled = false;
    loadKakaoMaps()
      .then((kakao) => {
        if (cancelled || !containerRef.current) return;
        if (!mapRef.current) {
          const center = start
            ? new kakao.maps.LatLng(start.lat, start.lng)
            : new kakao.maps.LatLng(37.5666, 126.9784); // 서울시청 fallback
          mapRef.current = new kakao.maps.Map(containerRef.current, {
            center,
            level: 7,
          });
          setMapReady(true);
        }
      })
      .catch((e) => {
        setError(e?.message ?? '지도 로드 실패');
      });
    return () => {
      cancelled = true;
    };
  }, [start]);

  // 컨테이너 크기 변경(모달 열림/창 크기 변경) 시 카카오 지도 relayout
  useEffect(() => {
    if (!containerRef.current) return;
    const el = containerRef.current;
    const obs = new ResizeObserver(() => {
      if (mapRef.current && window.kakao?.maps) {
        mapRef.current.relayout();
      }
    });
    obs.observe(el);
    return () => obs.disconnect();
  }, []);

  // 마커/폴리라인 다시 그리기
  useEffect(() => {
    if (!mapRef.current) return;
    const kakao = window.kakao;
    if (!kakao) return;

    // 기존 오버레이 제거
    overlaysRef.current.forEach((o) => o.setMap(null));
    overlaysRef.current = [];

    const bounds = new kakao.maps.LatLngBounds();
    let anyPoint = false;

    // 1. 결과가 있으면: 폴리라인 + 순서 배지
    if (result) {
      if (result.points && result.points.length > 0) {
        const path = result.points.map((p) => new kakao.maps.LatLng(p.lat, p.lng));
        const polyline = new kakao.maps.Polyline({
          path,
          strokeWeight: 5,
          strokeColor: '#2563eb',
          strokeOpacity: 0.85,
          strokeStyle: 'solid',
        });
        polyline.setMap(mapRef.current);
        overlaysRef.current.push(polyline);
        path.forEach((p) => { bounds.extend(p); anyPoint = true; });
      }

      // 출발 마커
      if (start) {
        const m = makeBadgeMarker(kakao, mapRef.current, start, '출발', '#16a34a');
        overlaysRef.current.push(m);
        bounds.extend(new kakao.maps.LatLng(start.lat, start.lng));
        anyPoint = true;
      }
      // 도착 마커 (별도면)
      if (end && (!start || end.lng !== start.lng || end.lat !== start.lat)) {
        const m = makeBadgeMarker(kakao, mapRef.current, end, '도착', '#dc2626');
        overlaysRef.current.push(m);
        bounds.extend(new kakao.maps.LatLng(end.lat, end.lng));
        anyPoint = true;
      }
      // 순서 배지
      result.orderedWaypoints?.forEach((w) => {
        const m = makeBadgeMarker(kakao, mapRef.current, { lng: w.lng, lat: w.lat },
          String(w.orderIndex + 1), '#2563eb', w.name);
        overlaysRef.current.push(m);
        bounds.extend(new kakao.maps.LatLng(w.lat, w.lng));
        anyPoint = true;
      });
    } else {
      // 결과 없을 때 — 입력 마커만
      if (start) {
        const m = makeBadgeMarker(kakao, mapRef.current, start, '출발', '#16a34a');
        overlaysRef.current.push(m);
        bounds.extend(new kakao.maps.LatLng(start.lat, start.lng));
        anyPoint = true;
      }
      if (end) {
        const m = makeBadgeMarker(kakao, mapRef.current, end, '도착', '#dc2626');
        overlaysRef.current.push(m);
        bounds.extend(new kakao.maps.LatLng(end.lat, end.lng));
        anyPoint = true;
      }
      waypoints.forEach((w, i) => {
        const m = makeBadgeMarker(kakao, mapRef.current, { lng: w.lng, lat: w.lat },
          String(i + 1), '#94a3b8', w.name);
        overlaysRef.current.push(m);
        bounds.extend(new kakao.maps.LatLng(w.lat, w.lng));
        anyPoint = true;
      });
    }

    if (anyPoint) {
      mapRef.current.setBounds(bounds, 60, 60, 60, 60);
    }
  }, [mapReady, start, end, waypoints, result]);

  if (error) {
    return (
      <div style={{ ...errorBoxStyle, height }}>
        지도 로드 실패: {error}
        <div style={{ fontSize: 11, marginTop: 6 }}>
          .env.local 의 VITE_KAKAO_JS_KEY 확인 + 카카오 앱 도메인 등록 확인
        </div>
      </div>
    );
  }

  return <div ref={containerRef} style={{ ...mapBoxStyle, height }} />;
}

function makeBadgeMarker(kakao: any, map: any, coord: Coord, label: string, color: string, tooltip?: string) {
  const html = `
    <div style="
      display: inline-flex; align-items: center; justify-content: center;
      width: 30px; height: 30px; border-radius: 50%;
      background: ${color}; color: #fff; font-size: 12px; font-weight: 600;
      border: 2px solid #fff; box-shadow: 0 1px 4px rgba(0,0,0,0.3);
      transform: translate(-50%, -50%);
    " title="${escapeHtml(tooltip ?? label)}">${escapeHtml(label)}</div>`;
  const overlay = new kakao.maps.CustomOverlay({
    position: new kakao.maps.LatLng(coord.lat, coord.lng),
    content: html,
    yAnchor: 0.5,
    xAnchor: 0.5,
  });
  overlay.setMap(map);
  return overlay;
}

function escapeHtml(s: string): string {
  return s.replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c] as string));
}

const mapBoxStyle: React.CSSProperties = {
  width: '100%',
  borderRadius: 8,
  border: '1px solid var(--border-primary)',
  background: 'var(--bg-tertiary)',
};
const errorBoxStyle: React.CSSProperties = {
  width: '100%', padding: 16,
  background: 'var(--bg-tertiary)', color: 'var(--color-danger)',
  border: '1px solid var(--border-primary)', borderRadius: 8,
  display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
  fontSize: 13,
};
