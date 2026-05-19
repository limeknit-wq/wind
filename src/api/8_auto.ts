import apiClient from './client';
import type { AutoContractMaster, AutoContractView, AutoEndorsement, AutoBGGJ } from '../types';

export const autoApi = {
  // ── Contract endpoints (/api/v1/auto/contracts) ──

  /** 자동차 계약현황 목록 조회 (기존) */
  getContracts: (params?: {
    storeCode?: string;
    org?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insuranceCompanyCode?: string;
    status?: string;
    contractor?: string;
    insured?: string;
  }) => apiClient.get<AutoContractMaster[]>('/v1/auto/contracts', { params }),

  /** 자동차 계약 목록 조회 (JOIN 포함 - 사원명, 점포명) */
  getContractViews: (params?: {
    storeCode?: string;
    org?: string;
    dateType?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insuranceCompanyCode?: string;
    status?: string;
    contractor?: string;
    insured?: string;
    vehicleNumber?: string;
    vehicleCategory?: string;
    insuranceType?: string;
    contractNumber?: number;
    employeeType?: string;
  }) => apiClient.get<AutoContractView[]>('/v1/auto/contracts/view', { params }),

  /** 자동차 계약 상세 조회 */
  getContract: (id: number) => apiClient.get<AutoContractMaster>(`/v1/auto/contracts/${id}`),

  /** 자동차 계약 등록 */
  registerContract: (data: Partial<AutoContractMaster>) => apiClient.post<AutoContractMaster>('/v1/auto/contracts', data),

  /** 만기 목록 조회 */
  getExpiryContracts: (params: {
    storeCode?: string;
    endDateFrom: string;
    endDateTo: string;
    insuranceCompanyCode?: string;
    status?: string;
    contractor?: string;
  }) => apiClient.get<AutoContractMaster[]>('/v1/auto/contracts/expiry', { params }),

  /** 수납/배서현황 통합 조회 */
  getPaymentEndorsements: (params?: {
    storeCode?: string;
    dateFrom?: string;
    dateTo?: string;
    insuranceCompanyCode?: string;
    paymentType?: string;
    employeeType?: string;
  }) => apiClient.get('/v1/auto/contracts/payment-endorsements', { params }),

  /** 배서 목록 조회 (계약ID별) */
  getEndorsements: (contractId: number) =>
    apiClient.get<AutoEndorsement[]>(`/v1/auto/contracts/${contractId}/endorsements`),

  /** 배서 등록 */
  registerEndorsement: (contractId: number, data: Partial<AutoEndorsement>) =>
    apiClient.post<AutoEndorsement>(`/v1/auto/contracts/${contractId}/endorsements`, data),

  // ── Compare endpoints (/api/v1/auto/compare) ──

  /** 비교견적 목록 조회 */
  getCompareList: (params?: {
    storeCode?: string;
    dateFrom?: string;
    dateTo?: string;
    vehicleNumber?: string;
    insuredName?: string;
    collectionEmployeeCode?: string;
    insuranceType?: string;
  }) => apiClient.get<AutoBGGJ[]>('/v1/auto/compare', { params }),

  /** 비교견적 등록 */
  registerCompare: (data: Partial<AutoBGGJ>) => apiClient.post<AutoBGGJ>('/v1/auto/compare', data),
};
