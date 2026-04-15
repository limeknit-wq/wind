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
};
