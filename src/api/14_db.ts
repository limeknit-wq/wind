import apiClient from './client';

export const dbApi = {
  // ── DB Distribution endpoints (/api/v1/db) ──

  /** 영업DB 분배 목록 조회 (조직/설계사별 분배 현황) */
  getDistributions: (params?: {
    storeCode?: string;
    distributionDate?: string;
    dbType?: string;
    distributionStatus?: string;
    employeeCode?: string;
    employeeName?: string;
  }) => apiClient.get('/v1/db/distributions', { params }),

  /** 영업DB 분배 저장 (조직/설계사 분배 처리) */
  saveDistribution: (data: {
    dbType?: string;
    distributionDate?: string;
    targetStoreCode?: string;
    targetEmployeeCode?: string;
    distributionCount?: number;
    memo?: string;
    items?: Array<Record<string, unknown>>;
  }) => apiClient.post('/v1/db/distributions', data),

  /** 영업DB 통계/분배현황 조회 */
  getDbStats: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    dbType?: string;
    orgCriteria?: string;
  }) => apiClient.get('/v1/db/stats', { params }),
};
