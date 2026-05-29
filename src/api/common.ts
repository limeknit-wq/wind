import apiClient from './client';
import type { CommonCode, ProductCode } from '../types';

export const commonApi = {
  // ── Common Code endpoints (/api/v1/common/codes) ──

  /** 공통코드 목록 조회 */
  getCodes: (params?: {
    representativeCode?: string;
  }) => apiClient.get<CommonCode[]>('/v1/common/codes', { params }),

  /** 공통코드 상세 조회 (대표코드별) */
  getDetailCodes: (representativeCode: string) =>
    apiClient.get<CommonCode[]>(`/v1/common/codes/${representativeCode}`),

  // ── Product Code endpoints (/api/v1/common/products) ──

  /** 상품코드 목록 조회 */
  getProducts: (params?: {
    partnerCompanyCode?: string;
    productName?: string;
    partnerProductCode?: string;
    recentOnly?: string;
  }) => apiClient.get<ProductCode[]>('/v1/common/products', { params }),

  /** 업로드 진행률 폴링 (로딩바 위에 current/total 표시용) */
  getUploadProgress: (uploadId: string) =>
    apiClient.get('/v1/common/codes/upload-progress', {
      params: { uploadId },
      skipLoading: true,
    } as any),
};
