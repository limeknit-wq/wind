import apiClient from './client';

export const statsApi = {
  /** 영업일보 — raw 계약 데이터 (프론트에서 집계) */
  getDailyReportContracts: (params?: {
    storeCode?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    contractType?: string;
    insurerType?: string;
    insurerCode?: string;
    paymentMethod?: string;
    employeeCode?: string;
    dataSource?: string;
  }) => apiClient.get<any[]>('/v1/stats/daily-report/contracts', { params }),

  /** 보험사별현황 — raw 계약 데이터 (프론트에서 집계) */
  getInsuranceStatusContracts: (params?: {
    storeCode?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insurerCode?: string;
    insurerType?: string;
    contractStatus?: string;
    paymentMethod?: string;
    productType?: string;
    employeeCode?: string;
    employmentType?: string;
    dataSource?: string;
  }) => apiClient.get<any[]>('/v1/stats/insurance-status/contracts', { params }),

  /** 부서별순위 — raw 계약 데이터 (프론트에서 집계) */
  getDeptRankingContracts: (params?: {
    storeCode?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insurerCode?: string;
    insurerType?: string;
    contractStatus?: string;
    paymentMethod?: string;
    productType?: string;
    dataSource?: string;
  }) => apiClient.get<any[]>('/v1/stats/dept-ranking/contracts', { params }),

  /** 보험사별순위 — raw 계약 데이터 (프론트에서 집계) */
  getInsuranceRankingContracts: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    dataSource?: string;
  }) => apiClient.get<any[]>('/v1/stats/insurance-ranking/contracts', { params }),

  /** 월별업적현황 — raw 계약 데이터 (프론트에서 집계) */
  getMonthlyPerformanceContracts: (params?: {
    storeCode?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insurerCode?: string;
    insurerType?: string;
    productType?: string;
    contractStatus?: string;
    paymentMethod?: string;
    employeeCode?: string;
    employmentType?: string;
    dataSource?: string;
  }) => apiClient.get<any[]>('/v1/stats/monthly-performance/contracts', { params }),

  /** 업적총괄 — 서버 집계 완료 데이터 */
  getPerformanceSummary: (params?: {
    storeCode?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insurerCode?: string;
    insurerType?: string;
    orgLevel?: string;
    contractStatus?: string;
    employmentType?: string;
    productType?: string;
    paymentMethod?: string;
    employeeCode?: string;
    employeeName?: string;
    includeSubOrg?: string;
    dataSource?: string;
  }) => apiClient.get<any[]>('/v1/stats/performance-summary', { params }),
};
