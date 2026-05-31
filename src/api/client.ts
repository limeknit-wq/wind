import axios from 'axios';
import { loadingStore } from '../store/loadingStore';

// 프론트 포트 ↔ 백엔드 포트 자동 매핑 (5173↔8080, 5174↔8081, ... 5178↔8085)
function resolveBaseURL(): string {
  const envUrl = import.meta.env.VITE_API_BASE_URL;
  if (typeof window !== 'undefined' && window.location.port) {
    const frontPort = parseInt(window.location.port, 10);
    if (frontPort >= 5173 && frontPort <= 5178) {
      const backPort = frontPort - 5173 + 8080;
      return `http://localhost:${backPort}/api`;
    }
  }
  return envUrl || '/api';
}

const apiClient = axios.create({
  baseURL: resolveBaseURL(),
  timeout: 180000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// 요청 인터셉터: JWT 토큰 자동 주입 + 로딩 시작 + AbortController 등록
apiClient.interceptors.request.use((config) => {
  if (!(config as any).skipLoading) loadingStore.increment();
  // AbortController: 요청 취소 지원
  if (!config.signal) {
    const controller = new AbortController();
    config.signal = controller.signal;
    (config as any)._abortController = controller;
    loadingStore.registerController(controller);
  }
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  // FormData 전송 시: 기본 application/json 헤더를 제거하여 axios가
  // multipart/form-data; boundary=... 를 자동으로 설정하게 함 (415 회피)
  if (typeof FormData !== 'undefined' && config.data instanceof FormData) {
    if (config.headers && 'Content-Type' in config.headers) {
      delete (config.headers as Record<string, unknown>)['Content-Type'];
    }
  }
  return config;
});

// 백엔드 Response 래핑 자동 언래핑
// { result, message, content, totalElements, ... } → 페이지네이션이면 { content, totalElements }, 아니면 content 반환
apiClient.interceptors.response.use((response) => {
  const ctrl = (response.config as any)._abortController;
  if (ctrl) loadingStore.unregisterController(ctrl);
  if (!(response.config as any).skipLoading) loadingStore.decrement();
  const data = response.data;
  if (data && typeof data === 'object' && 'result' in data && 'content' in data) {
    if (!data.result) {
      return Promise.reject(new Error(data.message || '요청 실패'));
    }
    if ('totalElements' in data) {
      const transformed: any = {
        content: data.content ?? [],
        totalElements: data.totalElements ?? 0,
        totalPages: data.totalPages ?? 1,
        currentPage: data.currentPage ?? 0,
      };
      if (data.details) transformed.details = data.details;
      // 페이지 표준 키 외 추가 메타(예: statusCounts) 자동 전달
      const reserved = new Set([
        'result', 'message', 'content', 'totalElements', 'totalPages', 'currentPage', 'details',
      ]);
      for (const k of Object.keys(data)) {
        if (!reserved.has(k)) transformed[k] = (data as any)[k];
      }
      response.data = transformed;
    } else {
      response.data = data.content ?? [];
    }
  }
  return response;
}, (error) => {
  const ctrl = (error.config as any)?._abortController;
  if (ctrl) loadingStore.unregisterController(ctrl);
  if (!(error.config as any)?.skipLoading) loadingStore.decrement();
  // 401 — 토큰 만료/유효하지 않음. 세션 정리 + 로그인 페이지로 강제 이동.
  // alert 중복 방지: 짧은 윈도우(2초) 안에는 한 번만 노출.
  if (error?.response?.status === 401) {
    const w = window as any;
    if (!w.__sessionExpiredHandled) {
      w.__sessionExpiredHandled = true;
      setTimeout(() => { w.__sessionExpiredHandled = false; }, 2000);
      localStorage.removeItem('token');
      localStorage.removeItem('user');
      localStorage.removeItem('loggedIn');
      localStorage.removeItem('selectedRole');
      window.alert('세션이 만료되었습니다. 다시 로그인해주세요.');
      window.location.href = '/';
    }
    return Promise.reject(new Error('세션이 만료되었습니다.'));
  }
  // 서버가 표준 래퍼({result:false, message})로 보낸 에러는 사용자용 메시지를 우선 노출
  const body = error?.response?.data;
  const serverMessage =
    body && typeof body === 'object' && typeof body.message === 'string' && body.message
      ? body.message
      : null;
  if (serverMessage) {
    return Promise.reject(new Error(serverMessage));
  }
  return Promise.reject(error);
});

export default apiClient;
