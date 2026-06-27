import apiClient from './client';
import type {
  PaymentProduct,
  PaymentRequest,
  PaymentConfirm,
  Refund,
  Credit,
  Settlement,
  PaymentStats,
} from '../types/payment';

/**
 * 상담지원 서비스 결제센터 API
 *
 * - 경로 prefix: '/v1/payment/...' (apiClient baseURL이 '/api'를 붙임)
 * - 응답 인터셉터가 백엔드 래퍼를 언래핑하므로 페이지에서는 res.data만 사용한다.
 * - 백엔드 미가동 상태에서는 .catch로 빈 결과 처리(페이지 크래시 금지).
 */
export const paymentApi = {
  // ── 상품/이용권 마스터 ──
  /** 상품·이용권 목록 조회 */
  getProducts: (params?: { category?: string; status?: string; keyword?: string }) =>
    apiClient.get<PaymentProduct[]>('/v1/payment/products', { params }),

  /** 상품·이용권 등록/수정 (id 있으면 수정) */
  saveProduct: (body: PaymentProduct) =>
    apiClient.post<PaymentProduct>('/v1/payment/products', body),

  // ── 결제요청 (송수신) ──
  /** 결제요청 송수신 내역 조회 */
  getRequests: (params?: {
    model?: string;
    direction?: string;
    status?: string;
    startDate?: string;
    endDate?: string;
    keyword?: string;
  }) => apiClient.get<PaymentRequest[]>('/v1/payment/requests', { params }),

  /** 결제요청 생성 (ROOT 결제전송 / 지사↔본사 결제요청) */
  createRequest: (body: PaymentRequest) =>
    apiClient.post<PaymentRequest>('/v1/payment/requests', body),

  /** 결제링크 발송 (카드정보는 PG가 처리, 시스템은 링크만 발송) */
  sendLink: (body: PaymentRequest) =>
    apiClient.post<PaymentRequest>('/v1/payment/requests/link', body),

  // ── 결제확인함 (관리자) ──
  /** 결제현황 조회 (입금확인/지급 처리 대상) */
  getConfirmList: (params?: {
    status?: string;
    method?: string;
    startDate?: string;
    endDate?: string;
    keyword?: string;
  }) => apiClient.get<PaymentConfirm[]>('/v1/payment/confirm', { params }),

  /** 입금확인/지급 처리 */
  confirmPayment: (id: number, body: { status: string }) =>
    apiClient.post<PaymentConfirm>(`/v1/payment/confirm/${id}`, body),

  // ── 환불 ──
  /** 환불요청 현황 조회 */
  getRefunds: (params?: { status?: string; startDate?: string; endDate?: string; keyword?: string }) =>
    apiClient.get<Refund[]>('/v1/payment/refunds', { params }),

  /** 환불요청 등록 (전액/부분/사유/수단) */
  requestRefund: (body: Refund) => apiClient.post<Refund>('/v1/payment/refunds', body),

  /** 환불요청 승인/반려 */
  approveRefund: (id: number, body: { status: string }) =>
    apiClient.post<Refund>(`/v1/payment/refunds/${id}/approve`, body),

  // ── 크레딧 ──
  /** 크레딧 충전/차감/잔액 내역 조회 */
  getCredits: (params?: { type?: string; startDate?: string; endDate?: string }) =>
    apiClient.get<Credit[]>('/v1/payment/credits', { params }),

  /** 크레딧 충전/차감 */
  chargeCredit: (body: { type: string; amount: number; description?: string }) =>
    apiClient.post<Credit>('/v1/payment/credits', body),

  // ── PG 정산 ──
  /** PG 정산 현황 조회 */
  getSettlements: (params?: { pgName?: string; status?: string; startDate?: string; endDate?: string }) =>
    apiClient.get<Settlement[]>('/v1/payment/settlements', { params }),

  // ── 통계 ──
  /** 결제/환불 통계 (요약 + 월별) */
  getStats: (params?: { startMonth?: string; endMonth?: string }) =>
    apiClient.get<PaymentStats>('/v1/payment/stats', { params }),
};
