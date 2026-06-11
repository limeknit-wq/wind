import apiClient from './client';
import type { Popup } from '../types';

export const systemApi = {
  // ── Popup endpoints (/api/v1/system/popups) ──

  /** 팝업 목록 조회 */
  getPopups: (params?: {
    businessUnit?: string;
    title?: string;
    useYn?: string;
    dateFrom?: string;
    dateTo?: string;
  }) => apiClient.get<Popup[]>('/v1/system/popups', { params }),

  /** 사용중인 팝업 목록 조회 */
  getActivePopups: () => apiClient.get<Popup[]>('/v1/system/popups/active'),

  /** 팝업 등록 */
  createPopup: (data: Partial<Popup>) => apiClient.post<Popup>('/v1/system/popups', data),

  /** 팝업 수정 */
  updatePopup: (id: number, data: Partial<Popup>) =>
    apiClient.put<Popup>(`/v1/system/popups/${id}`, data),

  /** 팝업 삭제 */
  deletePopup: (id: number) => apiClient.delete<void>(`/v1/system/popups/${id}`),

  // ── HRCODE endpoints ──

  /** SY_HRCODE 코드 목록 조회 (예: IS10=직책코드, IS01=보험사) */
  getHrCodes: (clCode: string) =>
    apiClient.get<{ code: string; name: string }[]>('/v1/system/generic/hrcode', { params: { clCode } }),

  // ── Income Close endpoints ──

  /** 소득정산대장 (소득마감) 조회 */
  getIncomeClose: (params?: {
    accyymm?: string;
    cdCompany?: string;
  }) => apiClient.get('/v1/system/income-close', { params }),
};
