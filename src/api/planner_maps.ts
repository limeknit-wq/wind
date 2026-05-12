/**
 * FC 모듈 — 주소 검색·지오코딩·경로 최적화 백엔드 호출.
 * 모든 외부 API 키는 백엔드 secrets-fc.yml 에 있음.
 */

import apiClient from './client';

// ───────────── 주소 검색 / 지오코딩 ─────────────

export interface AddressItem {
  zipNo?: string;
  roadAddr?: string;
  jibunAddr?: string;
  bdNm?: string;
  lng?: number;
  lat?: number;
}

export interface AddressSearchResult {
  totalCount: number;
  currentPage: number;
  countPerPage: number;
  items: AddressItem[];
  errorMessage?: string;
}

export const addressApi = {
  search: async (keyword: string, currentPage = 1, countPerPage = 10): Promise<AddressSearchResult> => {
    const res = await apiClient.get<AddressSearchResult>('/v1/planner/address/search', {
      params: { keyword, currentPage, countPerPage },
    });
    return res.data;
  },

  /** 사용자가 선택한 주소에 좌표 부여 */
  geocode: async (address: string): Promise<AddressItem> => {
    const res = await apiClient.get<AddressItem>('/v1/planner/address/geocode', {
      params: { address },
    });
    return res.data;
  },
};

// ───────────── 경로 최적화 ─────────────

export interface Coord {
  lng: number;
  lat: number;
}

export interface RouteWaypoint {
  id: string;
  name: string;
  lng: number;
  lat: number;
}

export interface RouteOptimizeRequest {
  start: Coord;
  /** 미지정 시 start = end (왕복) */
  end?: Coord;
  waypoints: RouteWaypoint[];
  /** 경유지 일괄 체류시간(초) */
  stopoverSeconds?: number;
}

export interface OrderedWaypoint {
  orderIndex: number;
  id: string;
  name: string;
  lng: number;
  lat: number;
}

export interface RouteOptimizeResult {
  totalDistance: number; // meter
  totalTime: number;     // second
  points: Coord[];       // 경로 폴리라인
  orderedWaypoints: OrderedWaypoint[];
}

export const routeApi = {
  optimize: async (req: RouteOptimizeRequest): Promise<RouteOptimizeResult> => {
    const res = await apiClient.post<RouteOptimizeResult>('/v1/planner/route/optimize', req);
    return res.data;
  },
};
