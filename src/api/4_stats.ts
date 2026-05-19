import apiClient from './client';
import type {
  DailyReport,
  DailyReportByPerson,
  DailyReportByOrg,
  DailyReportDetail,
  InsuranceStatus,
  DeptRanking,
  InsuranceRanking,
  MonthlyPerformance,
  PerformanceSummary,
} from '../types';

export const statsApi = {
  // ── 영업일보 (Daily Report) ──

  /** 영업일보 (본사/사업단) - legacy */
  getDailyReport: (params?: {
    storeCode?: string;
    org?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insuranceType?: string;
    insuranceCompanyCode?: string;
    orgLevel?: string;
  }) => apiClient.get<DailyReport[]>('/v1/stats/daily-report', { params }),

  /** 마감현황 - 영업일보(인별) */
  getDailyReportByPerson: (params?: {
    storeCode?: string;
    org?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    paymentMethod?: string;
    orgLevel?: string;
    contractType?: string;
    insurerType?: string;
    insurerCode?: string;
    employeeName?: string;
    employeeCode?: string;
    includeSubOrg?: string;
    dataSource?: string;
  }) => apiClient.get<DailyReportByPerson[]>('/v1/stats/daily-report/by-person', { params }),

  /** 마감현황 - 영업일보(조직) */
  getDailyReportByOrg: (params?: {
    storeCode?: string;
    org?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    paymentMethod?: string;
    orgLevel?: string;
    contractType?: string;
    insurerType?: string;
    insurerCode?: string;
    employeeName?: string;
    employeeCode?: string;
    includeSubOrg?: string;
    dataSource?: string;
  }) => apiClient.get<DailyReportByOrg[]>('/v1/stats/daily-report/by-org', { params }),

  /** 마감현황 - 영업일보 상세(하단 테이블) */
  getDailyReportDetail: (params?: {
    storeCode?: string;
    org?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    paymentMethod?: string;
    contractType?: string;
    insurerType?: string;
    insurerCode?: string;
    employeeName?: string;
    employeeCode?: string;
    includeSubOrg?: string;
  }) => apiClient.get<DailyReportDetail[]>('/v1/stats/daily-report/detail', { params }),

  // ── 보험사별 현황 (Insurance Status) ──

  /** 보험사별 현황 */
  getInsuranceStatus: (params?: {
    storeCode?: string;
    org?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insurerCode?: string;
    insurerType?: string;
    orgLevel?: string;
    contractStatus?: string;
    employmentType?: string;
    paymentMethod?: string;
    productType?: string;
    employeeCode?: string;
    includeSubOrg?: string;
    dataSource?: string;
  }) => apiClient.get<InsuranceStatus[]>('/v1/stats/insurance-status', { params }),

  // ── 부서별 순위 (Department Ranking) ──

  /** 부서별 순위 */
  getDeptRanking: (params?: {
    storeCode?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insurerCode?: string;
    insurerType?: string;
    rankingType?: string;
    queryType?: string;
    contractStatus?: string;
    paymentMethod?: string;
    productType?: string;
    dataSource?: string;
  }) => apiClient.get<DeptRanking[]>('/v1/stats/dept-ranking', { params }),

  // ── 보험사별 순위 (Insurance Ranking) ──

  /** 보험사별 순위 */
  getInsuranceRanking: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    rankingType?: string;
    registrationType?: string;
    insurerCode?: string;
    viewType?: string;
    dataSource?: string;
  }) => apiClient.get<InsuranceRanking[]>('/v1/stats/insurance-ranking', { params }),

  // ── 월별 실적 (Monthly Performance) ──

  /** 월별 실적 */
  getMonthlyPerformance: (params?: {
    storeCode?: string;
    org?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insurerCode?: string;
    insurerType?: string;
    productType?: string;
    contractStatus?: string;
    employmentType?: string;
    paymentMethod?: string;
    employeeCode?: string;
    dataSource?: string;
  }) => apiClient.get<MonthlyPerformance[]>('/v1/stats/monthly-performance', { params }),

  // ── 업적총괄 (Performance Summary) ──

  /** 업적총괄 */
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
  }) => apiClient.get<PerformanceSummary[]>('/v1/stats/performance-summary', { params }),
};
