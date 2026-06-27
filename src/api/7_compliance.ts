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

/* ──────────────────────────────────────────────────────────────
 * 광고심의 / 불법광고 / 블랙리스트 (작업자 E 전용 — 인라인 타입)
 * 경로: /v1/compliance/ad-review/...
 * ────────────────────────────────────────────────────────────── */

/** 광고물 심의 신청/현황 */
export interface AdReview {
  id: number;
  applyNo: string;        // 심의신청번호
  adTitle: string;        // 광고물명
  adType: string;         // 광고유형 (인쇄/온라인/SNS/영상/현수막)
  channel: string;        // 게재매체
  applicantName: string;  // 신청자
  storeName: string;      // 소속
  applyDate: string;      // 신청일
  reviewStatus: string;   // 심의상태 (접수/심의중/승인/조건부승인/반려)
  reviewDate: string;     // 심의완료일
  reviewer: string;       // 심의자
  validUntil: string;     // 광고유효기한
  opinion: string;        // 심의의견
}

/** 불법광고 적발/조치 */
export interface IllegalAd {
  id: number;
  detectDate: string;     // 적발일
  adTitle: string;        // 광고물명
  channel: string;        // 적발매체/경로
  violationType: string;  // 위반유형
  agentName: string;      // 관련설계사
  storeName: string;      // 소속
  severity: string;       // 위반등급 (경미/중대/심각)
  actionStatus: string;   // 조치상태 (미조치/조치중/완료)
  actionType: string;     // 조치내용 (삭제요청/경고/제재의뢰/고발)
  actionDate: string;     // 조치일
  remarks: string;        // 비고
}

/** 블랙리스트 */
export interface Blacklist {
  id: number;
  targetType: string;     // 대상구분 (설계사/대행업체/계약자)
  targetName: string;     // 대상명
  targetCode: string;     // 대상코드/사업자번호
  reasonCategory: string; // 사유분류
  reason: string;         // 등록사유
  registeredBy: string;   // 등록자
  registeredDate: string; // 등록일
  expireDate: string;     // 해제예정일
  status: string;         // 상태 (등록/해제)
  remarks: string;        // 비고
}

export const complianceApi = {
  // ── Ad Review endpoints (/api/v1/compliance/ad-review) ──

  /** 광고물 심의 목록 조회 (심의현황) */
  getAdReviews: (params?: {
    storeCode?: string;
    adType?: string;
    channel?: string;
    reviewStatus?: string;
    keyword?: string;
    startDate?: string;
    endDate?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<AdReview[]>('/v1/compliance/ad-review', { params }),

  /** 광고물 심의 신청/저장 */
  saveAdReview: (data: Partial<AdReview>) =>
    apiClient.post<AdReview>('/v1/compliance/ad-review', data),

  /** 불법광고 적발/조치 목록 조회 */
  getIllegalAds: (params?: {
    storeCode?: string;
    violationType?: string;
    actionStatus?: string;
    severity?: string;
    keyword?: string;
    startDate?: string;
    endDate?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<IllegalAd[]>('/v1/compliance/ad-review/illegal', { params }),

  /** 블랙리스트 목록 조회 */
  getBlacklist: (params?: {
    targetType?: string;
    status?: string;
    reasonCategory?: string;
    keyword?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<Blacklist[]>('/v1/compliance/ad-review/blacklist', { params }),

  /** 블랙리스트 등록/저장 */
  saveBlacklist: (data: Partial<Blacklist>) =>
    apiClient.post<Blacklist>('/v1/compliance/ad-review/blacklist', data),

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

  /** 제재조치통계 조회 */
  getSanctionStats: (params?: { storeCode?: string; startDate?: string; endDate?: string; sanctionCategory?: string }) =>
    apiClient.get('/v1/compliance/sanction/stats', { params }),

  /** 리스크감시지표 조회 */
  getRiskMonitoringIndicators: (params?: { storeCode?: string; baseMonth?: string; riskLevel?: string }) =>
    apiClient.get('/v1/compliance/risk-report/risk-monitoring-indicator', { params }),

  /** 금감원검사기초자료 조회 */
  getFssInspectionData: (params?: { storeCode?: string; baseMonth?: string; submitStatus?: string; keyword?: string }) =>
    apiClient.get('/v1/compliance/periodic-report/fss-inspection-data', { params }),
};
