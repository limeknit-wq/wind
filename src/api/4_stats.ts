import apiClient from './client';
import type {
  DailyReport,
  InsuranceStatus,
  DeptRanking,
  InsuranceRanking,
  MonthlyPerformance,
  PerformanceSummary,
} from '../types';

export const statsApi = {
  // ── 영업일보 (Daily Report) ──

  /** 영업일보 (본사/사업단) */
  getDailyReport: (params?: {
    org?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insuranceType?: string;
    insuranceCompanyCode?: string;
    orgLevel?: string;
  }) => apiClient.get<DailyReport[]>('/v1/stats/daily-report', { params }),

  // ── 보험사별 현황 (Insurance Status) ──

  /** 보험사별 현황 */
  getInsuranceStatus: (params?: {
    org?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
  }) => apiClient.get<InsuranceStatus[]>('/v1/stats/insurance-status', { params }),

  // ── 부서별 순위 (Department Ranking) ──

  /** 부서별 순위 */
  getDeptRanking: (params?: {
    performanceMonth?: string;
    orgLevel?: string;
  }) => apiClient.get<DeptRanking[]>('/v1/stats/dept-ranking', { params }),

  // ── 보험사별 순위 (Insurance Ranking) ──

  /** 보험사별 순위 */
  getInsuranceRanking: (params?: {
    performanceMonth?: string;
  }) => apiClient.get<InsuranceRanking[]>('/v1/stats/insurance-ranking', { params }),

  // ── 월별 실적 (Monthly Performance) ──

  /** 월별 실적 */
  getMonthlyPerformance: (params?: {
    org?: string;
    performanceMonthFrom?: string;
    performanceMonthTo?: string;
  }) => apiClient.get<MonthlyPerformance[]>('/v1/stats/monthly-performance', { params }),

  // ── 실적 요약 (Performance Summary) ──

  /** 실적 요약 */
  getPerformanceSummary: (params?: {
    org?: string;
    performanceMonth?: string;
  }) => apiClient.get<PerformanceSummary>('/v1/stats/performance-summary', { params }),
};
