import apiClient from './client';
import type {
  Complaint,
  InsuranceCompanyComplaint,
  ImperfectSales,
  ImperfectSalesStats,
  EducationCourse,
  EducationCompletion,
  RiskHighAmountLapse,
  RiskDuplicateContract,
  RiskSelfContract,
  RiskInactiveAgent,
  RiskMonthEndConcentrated,
  Sanction,
  RmsResult,
} from '../types';

export const complianceApi = {
  // ── Complaint Management endpoints (/api/v1/compliance/complaints) ──

  /** 민원 목록 조회 (필터 조건 적용) */
  getComplaints: (params?: {
    storeCode?: string;
    status?: string;
    complaintCategory?: string;
    employeeCode?: string;
    startDate?: string;
    endDate?: string;
    keyword?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<Complaint[]>('/v1/compliance/complaints', { params }),

  /** 민원 상세 조회 */
  getComplaint: (id: number) =>
    apiClient.get<Complaint>(`/v1/compliance/complaints/${id}`),

  /** 민원 등록 */
  registerComplaint: (data: Partial<Complaint>) =>
    apiClient.post<Complaint>('/v1/compliance/complaints', data),

  /** 민원 상태 변경 */
  updateComplaintStatus: (id: number, status: string) =>
    apiClient.put<void>(`/v1/compliance/complaints/${id}/status`, null, { params: { status } }),

  // ── Insurance Company Complaint endpoints (/api/v1/compliance/complaints/insurance-company) ──

  /** 보험사 민원(VOC) 목록 조회 */
  getInsuranceCompanyComplaints: (params?: {
    storeCode?: string;
    employeeCode?: string;
    insuranceCompanyCode?: string;
    complaintCategory?: string;
    processingCategory?: string;
    startDate?: string;
    endDate?: string;
    keyword?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<InsuranceCompanyComplaint[]>('/v1/compliance/complaints/insurance-company', { params }),

  /** 보험사 민원 등록 */
  registerInsuranceComplaint: (data: Partial<InsuranceCompanyComplaint>) =>
    apiClient.post<InsuranceCompanyComplaint>('/v1/compliance/complaints/insurance-company', data),

  // ── Imperfect Sales endpoints (/api/v1/compliance/complaints/imperfect-sales) ──

  /** 불완전판매 목록 조회 */
  getImperfectSales: (params?: {
    storeCode?: string;
    employeeCode?: string;
    insuranceCompanyCode?: string;
    imperfectType?: string;
    imperfectStatus?: string;
    startDate?: string;
    endDate?: string;
    keyword?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<ImperfectSales[]>('/v1/compliance/complaints/imperfect-sales', { params }),

  /** 불완전판매 통계 조회 */
  getImperfectSalesStats: (params?: {
    storeCode?: string;
    accyymm?: string;
    cdBranch?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<ImperfectSalesStats[]>('/v1/compliance/complaints/imperfect-sales/stats', { params }),

  // ── Education endpoints (/api/v1/compliance/education) ──

  /** 교육과정 목록 조회 */
  getCourses: (params?: {
    storeCode?: string;
    educationType?: string;
    educationCourseName?: string;
    startDate?: string;
    endDate?: string;
    keyword?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<EducationCourse[]>('/v1/compliance/education/courses', { params }),

  /** 교육과정 상세 조회 */
  getCourse: (serialNumber: number) =>
    apiClient.get<EducationCourse>(`/v1/compliance/education/courses/${serialNumber}`),

  /** 교육과정 이수현황 조회 */
  getCompletionStatus: (params?: {
    storeCode?: string;
    educationCourseSerialNumber?: number;
    startDate?: string;
    endDate?: string;
    employeeCode?: string;
    trainingCompletedYn?: string;
    keyword?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<EducationCompletion[]>('/v1/compliance/education/completion', { params }),

  // ── Monitoring endpoints (/api/v1/compliance/monitoring) ──

  /** 고액계약미유지 조회 */
  getHighAmountLapse: (params?: {
    storeCode?: string;
    baseMonth?: string;
    progressStatus?: string;
    employeeCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<RiskHighAmountLapse[]>('/v1/compliance/monitoring/high-amount-lapse', { params }),

  /** 동일계약분산계약 조회 */
  getDuplicateContracts: (params?: {
    storeCode?: string;
    baseMonth?: string;
    employeeCode?: string;
    progressStatus?: string;
    category?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<RiskDuplicateContract[]>('/v1/compliance/monitoring/duplicate-contracts', { params }),

  /** 자기계약 조회 */
  getSelfContracts: (params?: {
    storeCode?: string;
    baseMonth?: string;
    employeeCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<RiskSelfContract[]>('/v1/compliance/monitoring/self-contracts', { params }),

  /** 비가동자 조회 */
  getInactiveAgents: (params?: {
    storeCode?: string;
    baseMonth?: string;
    progressStatus?: string;
    employeeCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<RiskInactiveAgent[]>('/v1/compliance/monitoring/inactive-agents', { params }),

  /** 월말월초집중계약 조회 */
  getMonthEndConcentrated: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    category?: string;
    employeeCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<RiskMonthEndConcentrated[]>('/v1/compliance/monitoring/month-end-concentrated', { params }),

  // ── Sanction endpoints (/api/v1/compliance/sanctions) ──

  /** 제재 목록 조회 */
  getSanctions: (params?: {
    storeCode?: string;
    employeeCode?: string;
    sanctionCategory?: string;
    startDate?: string;
    endDate?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<Sanction[]>('/v1/compliance/sanctions', { params }),

  /** 제재 상세 조회 */
  getSanction: (serialNumber: number) =>
    apiClient.get<Sanction>(`/v1/compliance/sanctions/${serialNumber}`),

  /** 제재 등록 */
  registerSanction: (data: Partial<Sanction>) =>
    apiClient.post<Sanction>('/v1/compliance/sanctions', data),

  // ── RMS endpoints (/api/v1/compliance/rms) ──

  /** RMS 결과 조회 */
  getRmsResults: (params?: {
    storeCode?: string;
    accyymm?: string;
    cdBranch?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<RmsResult[]>('/v1/compliance/rms/results', { params }),

  /** RMS 가중치 조회 */
  getRmsWeights: (params?: {
    storeCode?: string;
    accyymm?: string;
    cdBranch?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<RmsResult[]>('/v1/compliance/rms/weights', { params }),

  // ── Periodic Report endpoints (/api/v1/compliance/periodic-reports) ──

  /** 정기보고서 조회 (reportNumber: 1~7) */
  getPeriodicReport: (reportNumber: number, params?: {
    storeCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get(`/v1/compliance/periodic-reports/${reportNumber}`, { params }),

  // ── Generic Compliance endpoints (/api/v1/compliance/generic) ──

  /** 현장점검이력 조회 */
  getFieldInspectionHistory: (params?: {
    storeCode?: string; startDate?: string; endDate?: string;
    inspectionType?: string; inspectionAgency?: string; progressStatus?: string;
    employeeCode?: string; page?: number; size?: number;
  }) => apiClient.get('/v1/compliance/generic/field-inspection-history', { params }),

  /** 종신계약다건설계사 조회 */
  getWholeLifeMulti: (params?: {
    storeCode?: string; baseMonth?: string; employeeCode?: string;
    page?: number; size?: number;
  }) => apiClient.get('/v1/compliance/generic/whole-life-multi', { params }),

  /** 유지율상세 조회 */
  getRetentionDetail: (params?: {
    storeCode?: string; baseMonth?: string; employeeCode?: string;
    insuranceCompanyCode?: string; page?: number; size?: number;
  }) => apiClient.get('/v1/compliance/generic/retention-detail', { params }),

  /** 연체율 조회 */
  getOverdueRate: (params?: {
    storeCode?: string; baseMonth?: string; employeeCode?: string;
    page?: number; size?: number;
  }) => apiClient.get('/v1/compliance/generic/overdue-rate', { params }),

  /** 재정보증이력 조회 */
  getGuaranteeHistory: (params?: {
    storeCode?: string; employeeName?: string; startDate?: string; endDate?: string;
    page?: number; size?: number;
  }) => apiClient.get('/v1/compliance/generic/guarantee-history', { params }),

  /** 이해관계계약 조회 */
  getInterestContract: (params?: {
    storeCode?: string; baseMonth?: string; employeeCode?: string;
    insuranceCompanyCode?: string; page?: number; size?: number;
  }) => apiClient.get('/v1/compliance/generic/interest-contract', { params }),

  /** 모집자수금자상이 조회 */
  getRecruiterCollectorDiff: (params?: {
    storeCode?: string; baseMonth?: string; employeeCode?: string;
    insuranceCompanyCode?: string; page?: number; size?: number;
  }) => apiClient.get('/v1/compliance/generic/recruiter-collector-diff', { params }),

  /** 인사유의자 조회 */
  getHrCautionPerson: (params?: {
    storeCode?: string; baseMonth?: string; employeeCode?: string;
    page?: number; size?: number;
  }) => apiClient.get('/v1/compliance/generic/hr-caution-person', { params }),

  /** 계약다건설계사 조회 */
  getContractMulti: (params?: { storeCode?: string; baseMonth?: string; employeeCode?: string; page?: number; size?: number }) =>
    apiClient.get('/v1/compliance/monitoring/contract-multi', { params }),
};
