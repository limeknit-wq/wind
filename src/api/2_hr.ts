import apiClient from './client';
import type { Employee, StoreMaster, EmployeeUserInfo } from '../types';

export const hrApi = {
  // ── Employee endpoints (/api/v1/hr/employees) ──

  /** 사원 목록 조회 (필터 조건 적용) */
  getEmployees: (params?: {
    storeCode?: string;
    employeeName?: string;
    employeeCode?: string;
    employmentType?: string;
    joinType?: string;
    headquartersCode?: string;
    businessUnitCode?: string;
    branchCode?: string;
    channel?: string;
  }) => apiClient.get<Employee[]>('/v1/hr/employees', { params }),

  /** 사원 상세 조회 (사원코드) */
  getEmployee: (employeeCode: string) =>
    apiClient.get<Employee>(`/v1/hr/employees/${employeeCode}`),

  /** 사원현황 조회 (조직 계층별 + 재직구분) */
  getEmployeeStatus: (params?: {
    storeCode?: string;
    headquartersCode?: string;
    businessUnitCode?: string;
    branchCode?: string;
    employmentType?: string;
    resignedYn?: string;
  }) => apiClient.get<Employee[]>('/v1/hr/employees/status', { params }),

  // ── Organization endpoints (/api/v1/hr/organizations) ──

  /** 조직 목록/트리 조회 */
  getOrganizations: (params?: {
    directStoreCode?: string;
  }) => apiClient.get<StoreMaster[]>('/v1/hr/organizations', { params }),

  /** 점포 목록 조회 (필터 조건 적용) */
  getStores: (params?: {
    storeCode?: string;
    storeName?: string;
    storeClassification?: string;
    companyCode?: string;
    channel?: string;
    headquartersCode?: string;
    businessUnitCode?: string;
    branchCode?: string;
    useYn?: string;
  }) => apiClient.get<StoreMaster[]>('/v1/hr/organizations/stores', { params }),

  /** 점포 상세 조회 (점포코드) */
  getStore: (storeCode: string) =>
    apiClient.get<StoreMaster>(`/v1/hr/organizations/stores/${storeCode}`),

  // ── Agent Code endpoints (/api/v1/hr/agent-codes) ──

  /** 사용인코드 목록 조회 (필터 조건 적용) */
  getAgentCodes: (params?: {
    employeeCode?: string;
    insuranceCompanyCode?: string;
    agentCode?: string;
    settlementStoreCode?: string;
  }) => apiClient.get<EmployeeUserInfo[]>('/v1/hr/agent-codes', { params }),
};
