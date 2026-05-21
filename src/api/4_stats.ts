import apiClient from './client';
import type {
  ContractMaster,
  PerformanceSummaryRow,
} from '../types';

export const statsApi = {
  // ── 영업일보 (Daily Report) ──

  /** 영업일보(인별,조직) - 드릴다운 상세용 */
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
  }) => apiClient.get<ContractMaster[]>('/v1/stats/daily-report/contracts', { params }),

  // ── 업적총괄 (Performance Summary) ──

  /** 업적총괄 - 서버 집계 (계약+재적사원 → 조직별 집계 행) */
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
  }) => apiClient.get<PerformanceSummaryRow[]>('/v1/stats/performance-summary', { params }),

  // ── 서버 집계 Aggregated Endpoints ──

  /** 월별업적현황 - 서버 집계 */
  getMonthlyPerformanceAggregated: (params?: {
    storeCode?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insurerCode?: string;
    insurerType?: string;
    contractStatus?: string;
    paymentMethod?: string;
    productType?: string;
    employeeCode?: string;
    dataSource?: string;
  }) => apiClient.get<any[]>('/v1/stats/monthly-performance/aggregated', { params }),

  /** 보험사별현황 - 서버 집계 */
  getInsuranceStatusAggregated: (params?: {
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
  }) => apiClient.get<any[]>('/v1/stats/insurance-status/aggregated', { params }),

  /** 부서별업적순위 - 서버 집계 */
  getDeptRankingAggregated: (params?: {
    storeCode?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    insurerCode?: string;
    insurerType?: string;
    contractStatus?: string;
    paymentMethod?: string;
    productType?: string;
    queryType?: string;
    rankingType?: string;
    dataSource?: string;
  }) => apiClient.get<any[]>('/v1/stats/dept-ranking/aggregated', { params }),

  /** 보험사별실적순위 - 서버 집계 */
  getInsuranceRankingAggregated: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    dataSource?: string;
    rankingType?: string;
  }) => apiClient.get<any[]>('/v1/stats/insurance-ranking/aggregated', { params }),

  /** 영업일보 - 서버 집계 */
  getDailyReportAggregated: (params?: {
    storeCode?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    contractType?: string;
    insurerType?: string;
    insurerCode?: string;
    paymentMethod?: string;
    employeeCode?: string;
    dataSource?: string;
  }) => apiClient.get<any[]>('/v1/stats/daily-report/aggregated', { params }),

  // ── 조직 사원 목록 (재적인원 계산용) ──

  /** 조직 소속 재직 사원 목록 (SY_마감_사원마스터, performanceMonth 지정 시 해당 월도 DB 조회) */
  getOrgEmployees: (params?: {
    storeCode?: string;
    performanceMonth?: string;
  }) => apiClient.get<{ employeeCode: string; employeeName: string; buName: string; hqName: string; brName: string; ctName: string; tmName: string }[]>('/v1/stats/org-employees', { params }),
};
