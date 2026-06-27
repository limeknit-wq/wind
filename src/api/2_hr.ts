import apiClient from './client';
import type { Employee, StoreMaster, EmployeeUserInfo } from '../types';

export const hrApi = {
  // ── Employee endpoints (/api/v1/hr/employees) ──

  /** 사원 목록 조회 (필터 조건 적용 + 페이지네이션) */
  getEmployees: (params?: {
    storeCode?: string;
    employeeName?: string;
    employeeCode?: string;
    employmentType?: string;
    rankCode?: string;
    joinType?: string;
    headquartersCode?: string;
    businessUnitCode?: string;
    branchCode?: string;
    channel?: string;
    dateType?: string;
    dateFrom?: string;
    dateTo?: string;
    closedOrgInclude?: string;
    positionCode?: string;
    uniqueNumber?: string;
    directOnly?: string;
    page?: number;
    size?: number;
    sort?: string;
  }) => apiClient.get<Employee[]>('/v1/hr/employees', { params }),

  /** 사원 상세 조회 (사원코드) */
  getEmployee: (employeeCode: string) =>
    apiClient.get<Employee>(`/v1/hr/employees/${employeeCode}`),

  /** 사원현황 조회 (조직 계층별 + 재직구분 + 페이지네이션) */
  getEmployeeStatus: (params?: {
    storeCode?: string;
    headquartersCode?: string;
    businessUnitCode?: string;
    branchCode?: string;
    employeeCode?: string;
    employeeName?: string;
    employmentType?: string;
    resignedYn?: string;
    dateFrom?: string;
    dateTo?: string;
    dateType?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<Employee[]>('/v1/hr/employees/status', { params }),

  /** 지점별 재적 현황 조회 */
  getBranchEnrollment: (params: {
    baseMonth: string;
    storeCode: string;
  }) => apiClient.get('/v1/hr/employees/branch-enrollment', { params }),

  // ── Organization endpoints (/api/v1/hr/organizations) ──

  /** 조직 목록/트리 조회 */
  getOrganizations: (params?: {
    storeCode?: string;
    directStoreCode?: string;
  }) => apiClient.get<StoreMaster[]>('/v1/hr/organizations', { params }),

  /** 점포 목록 조회 (필터 조건 적용 + 페이지네이션) */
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
    closedYn?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<StoreMaster[]>('/v1/hr/organizations/stores', { params }),

  /** 점포 상세 조회 (점포코드) */
  getStore: (storeCode: string, config?: any) =>
    apiClient.get<StoreMaster>(`/v1/hr/organizations/stores/${storeCode}`, config),

  // ── Generic HR endpoints (/api/v1/hr/generic) ──

  /** 전보/복직 조회 */
  getTransfers: (params?: {
    page?: number;
    size?: number;
    employeeCode?: string;
    progressStatus?: string;
    applicationCategory?: string;
    startDate?: string;
    endDate?: string;
    storeCode?: string;
    gubun?: string;
    belongBasis?: string;
  }) => apiClient.get('/v1/hr/generic/transfers', { params }),

  /** 해촉관리 조회 */
  getDismissals: (params?: {
    storeCode?: string;
    page?: number;
    size?: number;
    employeeCode?: string;
    processingStatus?: string;
    startDate?: string;
    endDate?: string;
  }) => apiClient.get('/v1/hr/generic/dismissals', { params }),

  /** 위촉관리 조회 */
  getAppointments: (params?: {
    storeCode?: string;
    page?: number;
    size?: number;
    insuranceCompanyCode?: string;
    insurerType?: string;
    employeeCode?: string;
    employeeName?: string;
    startDate?: string;
    endDate?: string;
  }) => apiClient.get('/v1/hr/generic/appointments', { params }),

  /** 위촉신청관리 상세 (사업단/본사) — 관리 행 선택 시 신청 리스트 조회 */
  getAppointmentDetail: (params: {
    serialNumber: number;
    storeCode?: string;
  }) => apiClient.get('/v1/hr/generic/appointments/detail', { params }),

  /** 지점임대차 조회 */
  getRents: (params?: { storeCode?: string; startDate?: string; endDate?: string }) =>
    apiClient.get('/v1/hr/generic/rents', { params }),

  /** 임차보증통계 조회 */
  getRentStats: (params?: { storeCode?: string; startDate?: string; endDate?: string }) =>
    apiClient.get('/v1/hr/generic/rent-stats', { params }),

  /** 보험사전산신청 조회 */
  getInsuranceItRequest: (params?: { storeCode?: string; requestType?: string; startDate?: string; endDate?: string }) =>
    apiClient.get('/v1/hr/generic/insurance-it-request', { params }),

  /** 보수교육 조회 */
  getContinuingEducation: (params?: {
    storeCode?: string;
    page?: number;
    size?: number;
    employeeCode?: string;
    startDate?: string;
    endDate?: string;
    associationId?: string;
  }) => apiClient.get('/v1/hr/generic/continuing-education', { params }),

  /** 재정보증(서울보증) 조회 */
  getGuarantees: (params?: {
    storeCode?: string;
    tabIndex?: string;
    startDate?: string;
    endDate?: string;
    status?: string;
    contractStatus?: string;
    enrollmentMethod?: string;
    category?: string;
    employeeCode?: string;
    employeeName?: string;
    renewalTarget?: string;
    billBaseMonth?: string;
  }) => apiClient.get('/v1/hr/generic/guarantees', { params }),

  /** 증명서발급 조회 */
  getCertificates: (params?: {
    storeCode?: string;
    page?: number;
    size?: number;
    startDate?: string;
    endDate?: string;
    certificateType?: string;
    status?: string;
    publishedYn?: string;
    issueEmployeeCode?: string;
    issueEmployeeName?: string;
  }) => apiClient.get('/v1/hr/generic/certificates', { params }),

  /** 보험사지점코드관리(본사) 조회 */
  getInsuranceBranchCodeHq: (params?: {
    page?: number;
    size?: number;
    storeCode?: string;
  }) => apiClient.get('/v1/hr/generic/insurance-branch-code-hq', { params }),

  /** 보험사해촉신청 조회 */
  getInsuranceDismissals: (params?: {
    storeCode?: string;
    page?: number;
    size?: number;
    startDate?: string;
    endDate?: string;
    registrationCategory?: string;
    insuranceCompanyCode?: string;
    buStatus?: string;
    hqStatus?: string;
    employeeCode?: string;
  }) => apiClient.get('/v1/hr/generic/insurance-dismissals', { params }),

  /** 퇴사신청관리 조회 */
  getResignations: (params?: {
    storeCode?: string;
    page?: number;
    size?: number;
    startDate?: string;
    endDate?: string;
    processingStatus?: string;
    category?: string;
    employeeCode?: string;
    dateType?: string;
    employeeCategory?: string;
    buProcessingStatus?: string;
    hqProcessingStatus?: string;
    dismissalCategory?: string;
    associationId?: string;
  }) => apiClient.get('/v1/hr/generic/resignations', { params }),

  /** 퇴사신청관리 상세 (보험사별 계약 목록) */
  getResignationDetail: (params: {
    serialNumber: number;
  }) => apiClient.get('/v1/hr/generic/resignations/detail', { params }),

  /** 위촉신청(지점) 사원 목록 */
  getAppointmentEmployees: (params?: {
    storeCode?: string;
    startMonth?: string;
    endMonth?: string;
    insuranceCompanyCode?: string;
    insurerType?: string;
    employeeCode?: string;
    employeeName?: string;
  }) => apiClient.get('/v1/hr/generic/appointment-employees', { params }),

  /** 위촉신청(지점) 사원별 상세 (위촉신청 리스트) */
  getAppointmentEmployeeDetail: (params: {
    employeeCode: string;
  }) => apiClient.get('/v1/hr/generic/appointment-employees/detail', { params }),

  /** 보험사소속이동신청 조회 (사원_인사일정표 기반) */
  getInsuranceTransfers: (params?: {
    storeCode?: string;
    insuranceCompanyCode?: string;
    startDate?: string;
    endDate?: string;
  }) => apiClient.get('/v1/hr/generic/insurance-transfers', { params }),

  /** 보험사소속이동신청 상세 조회 */
  getInsuranceTransferDetail: (params: {
    applicationSerialNumber: number;
    storeCode?: string;
  }) => apiClient.get('/v1/hr/generic/insurance-transfers/detail', { params }),

  /** 보험사지점코드신청 조회 (보험사별) */
  getInsuranceBranchCodeRequest: (params?: {
    storeCode?: string;
    page?: number;
    size?: number;
    startDate?: string;
    endDate?: string;
    applicationCategory?: string;
    insuranceCompanyCode?: string;
  }) => apiClient.get('/v1/hr/generic/insurance-branch-code-request', { params }),

  /** 보험사지점코드신청 조회 (소속별) */
  getInsuranceBranchCodeRequestByStore: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
  }) => apiClient.get('/v1/hr/generic/insurance-branch-code-request-by-store', { params }),

  /** 점포변경이력(조직변경이력) 조회 */
  getStoreChangeHistory: (params: { storeCode: string }, config?: any) =>
    apiClient.get('/v1/hr/organizations/change-history', { params, ...config }),

  /** 정보변경이력 조회 (SY_점포정보변경이력) */
  getStoreInfoChangeHistory: (params: { storeCode: string }, config?: any) =>
    apiClient.get('/v1/hr/organizations/info-change-history', { params, ...config }),

  /** 조직대표이력 조회 */
  getStoreDPHistory: (params: { storeCode: string }, config?: any) =>
    apiClient.get('/v1/hr/organizations/dp-history', { params, ...config }),

  /** 보험사지점코드 조회 (페이지네이션) */
  getInsuranceBranchCodes: (params?: {
    storeCode?: string;
    insuranceCompanyCode?: string;
    closedYn?: string;
    page?: number;
    size?: number;
  }, config?: any) => apiClient.get('/v1/hr/organizations/insurance-branch-codes', { params, ...config }),

  /** 협회 지점현황 조회 */
  getAssociationBranches: (params?: {
    storeCode?: string;
    associationRegisteredYn?: string;
  }) => apiClient.get('/v1/hr/organizations/association-branches', { params }),

  /** 협회 개설/변경/폐점 신청 조회 */
  getGSApplications: (params?: {
    headquartersCode?: string;
    branchCode?: string;
    applicationYear?: string;
    applicationMonth?: string;
    applicationInstallment?: string;
  }) => apiClient.get('/v1/hr/organizations/gs-applications', { params }),

  /** 지점연락망 조회 */
  getBranchContacts: (params?: {
    storeCode?: string;
  }) => apiClient.get('/v1/hr/organizations/branch-contacts', { params }),

  /** 사업단연락망 조회 */
  getBusinessUnitContacts: (params?: {
    storeCode?: string;
  }) => apiClient.get('/v1/hr/organizations/business-unit-contacts', { params }),

  // ── Agent Code endpoints (/api/v1/hr/agent-codes) ──

  /** 사용인코드 목록 조회 (필터 조건 적용 + 페이지네이션) */
  getAgentCodes: (params?: {
    storeCode?: string;
    employeeCode?: string;
    insuranceCompanyCode?: string;
    agentCode?: string;
    settlementStoreCode?: string;
    employeeName?: string;
    employmentType?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<EmployeeUserInfo[]>('/v1/hr/agent-codes', { params }),

  /** 사용인코드(사원) — 사원별 피벗 형식 조회 */
  getAgentCodesByEmployee: (params?: {
    storeCode?: string;
    employeeCode?: string;
    employeeName?: string;
    agentCode?: string;
    codeType?: string;
  }) => apiClient.get('/v1/hr/agent-codes/by-employee', { params }),

  /** 사용인코드_사업단(보험사) 조회 */
  getAgentCodesBusinessUnit: (params?: {
    storeCode?: string;
    agentCode?: string;
    employeeCode?: string;
    employeeName?: string;
    codeType?: string;
    insuranceCompanyCode?: string;
  }) => apiClient.get('/v1/hr/agent-codes/business-unit', { params }),

  /** 사업단(전산,비품)관리 조회 */
  getEquipment: (params?: {
    storeCode?: string;
    category?: string;
    categoryDetail?: string;
    categoryDetail2?: string;
    item?: string;
    assetNumber?: string;
    status?: string;
  }) => apiClient.get('/v1/hr/generic/equipment', { params }),

  /** 후보자등록 조회 */
  getCandidates: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    buProgressStatus?: string;
    hqProgressStatus?: string;
    employeeCode?: string;
    employeeName?: string;
    excludeHqApproval?: string;
    page?: number;
    size?: number;
  }) => apiClient.get('/v1/hr/generic/candidates', { params }),

  /** 위촉신청자 심사현황 카운트 */
  getCandidatesSummary: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
  }) => apiClient.get('/v1/hr/generic/candidates/summary', { params }),

  /** 후보자 위촉서류 파일 목록 */
  getCandidateFiles: (params: {
    employeeCode: string;
  }) => apiClient.get('/v1/hr/generic/candidates/files', { params }),

  /** 의무교육관리 조회 */
  getMandatoryEducation: (params?: { storeCode?: string; page?: number; size?: number }) =>
    apiClient.get('/v1/hr/generic/mandatory-education', { params }),

  /** 사용인감대장 조회 */
  getSealLedger: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    registrationCategory?: string;
    employeeCode?: string;
    processingStatus?: string;
  }) => apiClient.get('/v1/hr/generic/seal-ledger', { params }),

  /** 법인서류신청 조회 */
  getCorpDocs: (params?: {
    storeCode?: string;
    page?: number;
    size?: number;
    startDate?: string;
    endDate?: string;
    status?: string;
    employeeCode?: string;
  }) => apiClient.get('/v1/hr/generic/corp-docs', { params }),

  /** 본사(전산,비품)관리 조회 */
  getHqEquipment: (params?: {
    category?: string;
    categoryDetail?: string;
    item?: string;
    startDate?: string;
    endDate?: string;
    status?: string;
  }) => apiClient.get('/v1/hr/generic/hq-equipment', { params }),

  /** FC소득신고리스트 조회 */
  getFcIncomeReport: (params?: {
    storeCode?: string;
    page?: number;
    size?: number;
    startDate?: string;
    endDate?: string;
  }) => apiClient.get('/v1/hr/generic/fc-income-report', { params }),

  /** 재정보증이력조회 */
  getGuaranteeHistory: (params?: {
    storeCode?: string;
    renewalTarget?: string;
    contractStatus?: string;
    enrollmentMethod?: string;
    employeeName?: string;
  }) => apiClient.get('/v1/hr/generic/guarantee-history', { params }),

  /** 이행보증 가입신청·증액대상자 조회 (tabIndex 0=가입신청, 1=증액대상자) */
  getPerformanceGuarantees: (params?: {
    storeCode?: string;
    tabIndex?: string;
    startDate?: string;
    endDate?: string;
    status?: string;
    guaranteeType?: string;
    employmentType?: string;
    baseMonth?: string;
    employeeName?: string;
  }) => apiClient.get('/v1/hr/generic/performance-guarantees', { params }),

  /** 법원서류관리 조회 */
  getCourtDocs: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    category?: string;
    searchCondition?: string;
    searchKeyword?: string;
    receiverName?: string;
  }) => apiClient.get('/v1/hr/generic/court-docs', { params }),

  /** 사업단비번관리 조회 */
  getBuPasswords: (params?: {
    storeCode?: string;
    page?: number;
    size?: number;
    periodType?: string;
    startMonth?: string;
    endMonth?: string;
    jobGroup?: string;
    employmentStatus?: string;
    employeeCode?: string;
    employeeName?: string;
    formType?: string;
  }) => apiClient.get('/v1/hr/generic/bu-passwords', { params }),

  /** 사원정보(관리자) 서브탭 데이터 조회 */
  getEmployeeDetail: (params: {
    employeeCode: string;
    tab: string;
  }) => apiClient.get('/v1/hr/generic/employee-detail', { params }),

  // ── Insurance Management endpoints (/api/v1/hr/insurance-management) ──

  /** 4대보험관리 조회 */
  getInsuranceManagement: (params?: {
    storeCode?: string;
    employeeCode?: string;
    category?: string;
    progressStatus?: string;
  }) => apiClient.get('/v1/hr/insurance-management', { params }),

  // ── 설계사 자가설문 endpoints (/api/v1/hr/employee-surveys) ──

  /** 설계사 자가설문 목록 조회 (성명/작성일 범위 + 페이지네이션) */
  getEmployeeSurveys: (params?: {
    applicantName?: string;
    writtenDateFrom?: string;
    writtenDateTo?: string;
    page?: number;
    size?: number;
  }) => apiClient.get('/v1/hr/employee-surveys', { params }),

  /** 설계사 자가설문 상세 조회 (응답 포함) */
  getEmployeeSurvey: (id: number) =>
    apiClient.get(`/v1/hr/employee-surveys/${id}`),

  /** 설계사 자가설문 등록 */
  createEmployeeSurvey: (data: {
    applicantName: string;
    phone?: string;
    careerYears?: number | null;
    careerMonths?: number | null;
    currentAffiliation?: string;
    desiredBranch?: string;
    writtenDate?: string;
    employeeCode?: string;
    part1: (number | null)[];
    part2: (number | null)[];
    q13?: string;
    q14?: string;
    agreedPrivacy: boolean;
  }) => apiClient.post('/v1/hr/employee-surveys', data),

  /** 설계사 자가설문 삭제 */
  deleteEmployeeSurvey: (id: number) =>
    apiClient.delete(`/v1/hr/employee-surveys/${id}`),

  // ── 우수인증설계사 endpoints (/api/v1/hr/certified-agents) ──

  /** 우수인증설계사 목록 조회 (등록/현황) */
  getCertifiedAgents: (params?: {
    storeCode?: string;
    certificationYear?: string;
    certificationGrade?: string;
    certificationStatus?: string;
    employeeCode?: string;
    employeeName?: string;
  }) => apiClient.get('/v1/hr/certified-agents', { params }),
};
