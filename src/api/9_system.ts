import apiClient from './client';

export const systemApi = {
  // ── Popup endpoints (/api/v1/system/popups) ──

  /** 팝업 목록 조회 */
  getPopups: (params?: {
    businessUnit?: string;
    title?: string;
    useYn?: string;
    dateFrom?: string;
    dateTo?: string;
  }) => apiClient.get('/v1/system/popups', { params }),

  /** 사용중인 팝업 목록 조회 */
  getActivePopups: () => apiClient.get('/v1/system/popups/active'),

  /** 팝업 등록 */
  createPopup: (data: any) => apiClient.post('/v1/system/popups', data),

  /** 팝업 수정 */
  updatePopup: (id: number, data: any) =>
    apiClient.put(`/v1/system/popups/${id}`, data),

  /** 팝업 삭제 */
  deletePopup: (id: number) => apiClient.delete(`/v1/system/popups/${id}`),
};
