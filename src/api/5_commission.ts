import apiClient from './client';
import type {
  CommissionSummaryEmployee,
  CommissionDetailEmployee,
  PayPaymentByItem,
  PayPaymentByPolicy,
  CommissionAccumulation,
  UnrecoveredMaster,
  PageResponse,
} from '../types';

export const commissionApi = {
  // ── Summary endpoints (/api/v1/commission/summary) ──

  /** 설계사별현황 - 수수료집계 조회 (업적년월 + 조직 필터) */
  getSummary: (params?: {
    performanceMonth?: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
    centerCode?: string;
    teamCode?: string;
    employeeCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionSummaryEmployee>>('/v1/commission/summary', { params }),

  /** 수수료내역조회(본인) - 사원코드 기준 개인 수수료 이력 조회 */
  getPersonalSummary: (params?: {
    employeeCode?: string;
    startMonth?: string;
    endMonth?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionSummaryEmployee>>('/v1/commission/summary/personal', { params }),

  // ── Payment endpoints (/api/v1/commission/payment) ──

  /** 지급수수료(설계사별) - 인명별항목 조회 */
  getPaymentByAgent: (params?: {
    paymentMonth?: string;
    employeeCode?: string;
    commissionCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<PayPaymentByItem>>('/v1/commission/payment/by-agent', { params }),

  /** 지급수수료(증번별) - 증권번호별항목 조회 */
  getPaymentByPolicy: (params?: {
    paymentMonth?: string;
    employeeCode?: string;
    policyNumber?: string;
    commissionCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<PayPaymentByPolicy>>('/v1/commission/payment/by-policy', { params }),

  /** 지급상세내역 - 사원별 수수료상세 조회 */
  getPaymentDetail: (params?: {
    performanceMonth?: string;
    employeeCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionDetailEmployee>>('/v1/commission/payment/detail', { params }),

  /** 수수료건별리스트 - 업적년월 기준 수수료 목록 */
  getPaymentList: (params?: {
    performanceMonth?: string;
    headquartersCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionDetailEmployee>>('/v1/commission/payment/list', { params }),

  // ── Reserve endpoints (/api/v1/commission/reserve) ──

  /** 적립금관리 - 적립금 목록 조회 (필터 지원) */
  getReserve: (params?: {
    accumulationDate?: string;
    employeeCode?: string;
    accumulationType?: string;
    headquartersCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionAccumulation>>('/v1/commission/reserve', { params }),

  // ── Unreturned endpoints (/api/v1/commission/unreturned) ──

  /** 미환수관리 - 미환수 목록 조회 (필터 지원) */
  getUnreturned: (params?: {
    unrecoveredDate?: string;
    employeeCode?: string;
    headquartersCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<UnrecoveredMaster>>('/v1/commission/unreturned', { params }),
};
