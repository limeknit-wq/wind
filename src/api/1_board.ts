import apiClient from './client';
import type { BoardPost } from '../types/board';

export const boardApi = {
  /** 게시판 글 목록 조회 (페이징 + 검색) */
  getPosts: (boardId: string, params?: {
    page?: number;
    size?: number;
    searchField?: string;
    searchKeyword?: string;
  }) => apiClient.get<{ content: BoardPost[]; totalElements: number; totalPages: number; currentPage: number }>(
    `/v1/board/${boardId}/posts`, { params }
  ),

  /** 게시판 글 상세 조회 */
  getPost: (boardId: string, postId: number) =>
    apiClient.get(`/v1/board/${boardId}/posts/${postId}`),

  /** 첨부파일 목록 */
  getFiles: (boardId: string, postId: number) =>
    apiClient.get(`/v1/board/${boardId}/posts/${postId}/files`),

  /** 게시판 메뉴 목록 */
  getMenus: () => apiClient.get('/v1/board/menus'),

  /* ── 플래너 공지사항 ── */
  /** 플래너 공지 목록 */
  getPlannerNotices: (params?: { page?: number; size?: number; category?: string; keyword?: string }) =>
    apiClient.get('/v1/planner/notices', { params }),

  /** 플래너 공지 상세 */
  getPlannerNotice: (id: number) =>
    apiClient.get(`/v1/planner/notices/${id}`),

  /** 플래너 공지 등록 요청 */
  createPlannerNotice: (data: { category: string; title: string; content: string }) =>
    apiClient.post('/v1/planner/notices', data),

  /* ── 플래너 1:1 문의 ── */
  /** 플래너 문의 목록 */
  getPlannerInquiries: (params?: { page?: number; size?: number; status?: string }) =>
    apiClient.get('/v1/planner/inquiries', { params }),

  /** 플래너 문의 상세 */
  getPlannerInquiry: (id: number) =>
    apiClient.get(`/v1/planner/inquiries/${id}`),

  /** 플래너 문의 작성 */
  createPlannerInquiry: (data: { category: string; title: string; content: string }) =>
    apiClient.post('/v1/planner/inquiries', data),
};
