import apiClient from './client';
import type { MyInfo, MyCommission, PageResponse } from '../types';

export const mypageApi = {
  // ── 내 정보 (My Info) ──

  /** 내 정보 조회 */
  getInfo: (params: {
    storeCode?: string;
    employeeCode: string;
  }) => apiClient.get<MyInfo>('/v1/mypage/info', { params }),

  // ── 수수료내역조회 - 본인 (Personal Commission) ──

  /** 수수료내역조회 (본인) */
  getCommission: (params?: {
    storeCode?: string;
    employeeCode?: string;
    performanceMonthFrom?: string;
    performanceMonthTo?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<MyCommission>>('/v1/mypage/commission', { params }),

  // ── 수수료내역조회 - 사업단 (Unit Commission) ──

  /** 수수료내역조회 (사업단) */
  getCommissionUnit: (params?: {
    storeCode?: string;
    employeeCode?: string;
    performanceMonthFrom?: string;
    performanceMonthTo?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<MyCommission>>('/v1/mypage/commission/unit', { params }),
};
