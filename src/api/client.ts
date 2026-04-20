import axios from 'axios';
import { loadingStore } from '../store/loadingStore';

const apiClient = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL || '/api',
  timeout: 60000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// 요청 인터셉터: JWT 토큰 자동 주입 + 로딩 시작
apiClient.interceptors.request.use((config) => {
  loadingStore.increment();
  const token = sessionStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// 백엔드 Response 래핑 자동 언래핑
// { result, message, content, totalElements, ... } → 페이지네이션이면 { content, totalElements }, 아니면 content 반환
apiClient.interceptors.response.use((response) => {
  loadingStore.decrement();
  const data = response.data;
  if (data && typeof data === 'object' && 'result' in data && 'content' in data) {
    if (!data.result) {
      return Promise.reject(new Error(data.message || '요청 실패'));
    }
    if ('totalElements' in data) {
      response.data = {
        content: data.content ?? [],
        totalElements: data.totalElements ?? 0,
        totalPages: data.totalPages ?? 1,
        currentPage: data.currentPage ?? 0,
      };
    } else {
      response.data = data.content ?? [];
    }
  }
  return response;
}, (error) => {
  loadingStore.decrement();
  return Promise.reject(error);
});

export default apiClient;
