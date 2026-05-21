import apiClient from './client';
import type {
  DailyReport,
  ContractMaster,
  InsuranceStatus,
  DeptRanking,
  InsuranceRanking,
  MonthlyPerformance,
  PerformanceSummary,
  PerformanceSummaryRow,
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

  /** 영업일보(인별,조직) - ContractService 위임, 집계는 프론트 */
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

  /** 보험사별 현황 — ContractService 위임, 집계는 프론트에서 처리 */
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
    dataSource?: string;
  }) => apiClient.get<ContractMaster[]>('/v1/stats/insurance-status/contracts', { params }),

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

  /** 부서별 업적순위 — ContractService 위임, 집계는 프론트에서 처리 */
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
  }) => apiClient.get<ContractMaster[]>('/v1/stats/dept-ranking/contracts', { params }),

  // ── 보험사별 순위 (Insurance Ranking) ──

  /** 보험사별 순위 (legacy) */
  getInsuranceRanking: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    rankingType?: string;
    registrationType?: string;
    insurerCode?: string;
    viewType?: string;
    dataSource?: string;
  }) => apiClient.get<InsuranceRanking[]>('/v1/stats/insurance-ranking', { params }),

  /** 보험사별 실적순위 - ContractService 위임, 집계는 프론트 */
  getInsuranceRankingContracts: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    dataSource?: string;
  }) => apiClient.get<ContractMaster[]>('/v1/stats/insurance-ranking/contracts', { params }),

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

  // ── 조직 사원 목록 (재적인원 계산용) ──

  /** 조직 소속 재직 사원 목록 (SY_마감_사원마스터, performanceMonth 지정 시 해당 월도 DB 조회) */
  getOrgEmployees: (params?: {
    storeCode?: string;
    performanceMonth?: string;
  }) => apiClient.get<{ employeeCode: string; employeeName: string; buName: string; hqName: string; brName: string; ctName: string; tmName: string }[]>('/v1/stats/org-employees', { params }),
};
