import apiClient from './client';
import type {
  CommissionSummaryEmployee,
  CommissionDetailEmployee,
  CommissionPaymentBranchDetail,
  PayPaymentByItem,
  PayPaymentByPolicy,
  CommissionAccumulation,
  UnrecoveredMaster,
  PageResponse,
} from '../types';

export const commissionApi = {
  // ── Summary endpoints (/api/v1/commission/summary) ──

  /** 설계사별현황 - 수수료집계 조회 (enrichCrossTableFields 포함) */
  getSummary: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    performanceMonthTo?: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
    centerCode?: string;
    teamCode?: string;
    employeeCode?: string;
    activeOnly?: string;
    pointInTime?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionSummaryEmployee>>('/v1/commission/summary', { params }),

  /** 수당명세서(조직/사업단) - 크로스테이블 없이 빠른 조회 */
  getAllowanceSummary: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    performanceMonthTo?: string;
    employeeCode?: string;
    activeOnly?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionSummaryEmployee>>('/v1/commission/summary/allowance', { params }),

  /** 수수료명세서 상세보기 - 수당명세서(조직) 모달 */
  getAllowanceDetail: (params: {
    performanceMonth: string;
    employeeCode: string;
    testMode?: boolean;
  }) => apiClient.get('/v1/commission/summary/allowance/detail', { params }),

  /** 수당명세서(사업단)_시점별 - 사원점포변경이력 기반 소속 필터 */
  getAllowancePointInTime: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    employeeCode?: string;
    activeOnly?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionSummaryEmployee>>('/v1/commission/summary/allowance/point-in-time', { params }),

  /** 수수료내역조회(본인) - 사원코드 기준 개인 수수료 이력 조회 */
  getPersonalSummary: (params?: {
    storeCode?: string;
    employeeCode?: string;
    startMonth?: string;
    endMonth?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionSummaryEmployee>>('/v1/commission/summary/personal', { params }),

  // ── Payment endpoints (/api/v1/commission/payment) ──

  /** 지급수수료(설계사별) - SP P_지급_수수료현황_사원
   *  businessUnitCode=사업단코드, 본부/지점/센터/팀은 조직 LIKE 필터 */
  getPaymentByAgent: (params?: {
    paymentMonth?: string;
    businessUnitCode?: string;
    headquartersCode?: string;
    subBranchCode?: string;
    centerCode?: string;
    teamCode?: string;
    employeeCode?: string;
    inquiryGrade?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<PayPaymentByItem>>('/v1/commission/payment/by-agent', { params }),

  /** 지급수수료(증번별) - 증권번호별항목 조회 */
  getPaymentByPolicy: (params?: {
    storeCode?: string;
    paymentMonth?: string;
    employeeCode?: string;
    policyNumber?: string;
    commissionCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<PayPaymentByPolicy>>('/v1/commission/payment/by-policy', { params }),

  /** 지급상세내역(표준) - 수수료상세_사원 다중 필터 조회 */
  getPaymentDetail: (params?: {
    storeCode?: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
    centerCode?: string;
    teamCode?: string;
    performanceMonth?: string;
    performanceMonthTo?: string;
    employeeCode?: string;
    policyNumber?: string;
    contractType?: string;
    insuranceTypeCode?: string;
    insuranceCompanyCode?: string;
    commissionType?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionDetailEmployee>>('/v1/commission/payment/detail', { params }),

  /** 지급상세내역 - SP P_수수료상세검색 기반 raw rows (GROUP BY 없음, FC/OV merge 없음) */
  getPaymentDetailRaw: (params?: {
    storeCode?: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
    centerCode?: string;
    teamCode?: string;
    performanceMonth?: string;
    performanceMonthTo?: string;
    employeeCode?: string;
    commissionName?: string;
    policyNumber?: string;
    insuranceTypeCode?: string;
    insuranceCompanyCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<any>('/v1/commission/payment/detail-raw', { params }),

  /** 수수료건별리스트 - 업적년월 기준 수수료 목록 */
  getPaymentList: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    headquartersCode?: string;
    insuranceTypeCode?: string;
    insuranceCompanyCode?: string;
    policyNumber?: string;
    employeeCode?: string;
    commissionName?: string;
    managementMode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionDetailEmployee>>('/v1/commission/payment/list', { params }),

  // ── Transfer Fund Statement endpoints (/api/v1/commission/transfer-fund) ──

  /** 배치명세 조회 (수수료지급_지사상세 + Employee 조인) */
  getTransferFundBatch: (params: {
    storeCode?: string;
    performanceMonth: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
    teamCode?: string;
    commissionGrade?: number;
    excludePayment?: string;
    displayType?: string;
  }) => apiClient.get<CommissionPaymentBranchDetail[]>('/v1/commission/transfer-fund/batch', { params }),

  /** 월별 정산 명세서 조회 (수수료집계_사원 + Employee 조인) */
  getTransferFundMonthly: (params: {
    storeCode?: string;
    performanceMonth: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
    centerCode?: string;
    teamCode?: string;
    commissionGrade?: number;
    excludePayment?: string;
    displayType?: string;
  }) => apiClient.get<CommissionSummaryEmployee[]>('/v1/commission/transfer-fund/monthly', { params }),

  /** MegaNet 이전자금명세서 직접 조회 (PayJungSanF_s SP 결과) */
  getTransferFundSummary: (params: {
    performanceMonth: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
  }) => apiClient.get<any>('/v1/commission/transfer-fund/summary', { params }),

  /** 수수료 명세표 — 보험사+분류별 집계 (전역 로딩바 제외 — 느린 쿼리) */
  getTransferFundSpecTable: (params: {
    performanceMonth: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
  }) => apiClient.get<any>('/v1/commission/transfer-fund/spec-table', { params, skipLoading: true } as any),

  /** 보험사 급여 상세 — 선택 보험사의 수수료 구분별 초회/유지 집계 */
  getTransferFundInsurerDetail: (params: {
    performanceMonth: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
    partnerCompany: string;
  }) => apiClient.get<any>('/v1/commission/transfer-fund/insurer-detail', { params }),

  /** 수수료 명세 상세 — 선택 보험사의 개별 계약 내역 */
  getTransferFundPolicyDetail: (params: {
    performanceMonth: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
    partnerCompany: string;
    firstMaintType?: string;
  }) => apiClient.get<any>('/v1/commission/transfer-fund/policy-detail', { params }),

  /** 예외처리 항목 상세 — 정산표 드릴다운 (②③⑥⑧⑩ 항목) */
  getTransferFundExceptionDetail: (params: {
    performanceMonth: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
    itemName: string;
  }) => apiClient.get<any>('/v1/commission/transfer-fund/exception-detail', { params }),

  // ── Reserve endpoints (/api/v1/commission/reserve) ──

  /** 적립금관리 - 적립금 목록 조회 (필터 지원) */
  getReserve: (params?: {
    storeCode?: string;
    accumulationDate?: string;
    employeeCode?: string;
    accumulationType?: string;
    headquartersCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionAccumulation>>('/v1/commission/reserve', { params }),

  /** 적립금관리 - 상세 조회 (사원별 이력 + 행별 전월잔액/당월잔액, 전체사원조회 지원) */
  getReserveDetail: (params: {
    employeeCode?: string;
    accumulationType?: string;
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CommissionAccumulation>>('/v1/commission/reserve/detail', { params }),

  // ── Unreturned endpoints (/api/v1/commission/unreturned) ──

  /** 미환수관리 - 미환수 목록 조회 (필터 지원) */
  getUnreturned: (params?: {
    storeCode?: string;
    unrecoveredDate?: string;
    employeeCode?: string;
    headquartersCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<UnrecoveredMaster>>('/v1/commission/unreturned', { params }),

  // ── Branch Detail / Summary endpoints ──

  /** FC수당내역 (지사별 상세) 조회 */
  getPaymentBranchDetail: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
    teamCode?: string;
  }) => apiClient.get('/v1/commission/payment/branch-detail', { params }),

  /** 수수료지급현황 (지사별 요약) 조회 */
  getPaymentBranchSummary: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    employeeCode?: string;
  }) => apiClient.get('/v1/commission/payment/branch-summary', { params }),

  // ── Settlement endpoints ──

  /** 소득정산 조회 */
  getSettlement: (params?: {
    performanceMonth?: string;
    storeCode?: string;
  }) => apiClient.get('/v1/commission/settlement', { params }),

  // ── Business Income endpoints ──

  /** 사업소득 지급명세서제출 조회 */
  getBusinessIncomeDeclaration: (params?: {
    storeCode?: string;
    payment?: string;
  }) => apiClient.get('/v1/commission/business-income/declaration', { params }),

  /** 예외처리[수입_지급] 조회 */
  getException: (params?: {
    performanceMonth?: string;
    performanceMonthTo?: string;
    storeCode?: string;
    collectionEmployee?: string;
    processingEmployee?: string;
    insuranceCompanyCode?: string;
    paymentDeductionItem?: string;
    exceptionType?: string;
  }) => apiClient.get('/v1/commission/exception', { params }),

  // ── 5_rule: 규정관리 ──

  /** 사원지급율등록(A) — SP: P_사원지급율등록A_조회 */
  getEmployeePayRate: (params?: {
    storeCode?: string; employeeCode?: string; resignedStatus?: string;
  }) => apiClient.get('/v1/commission/regulation/employee-pay-rate', { params }),

  /** 사원지급율등록(A) 등급 조회 — SP: P_사원지급율등록A_등급_조회 */
  getEmployeePayRateGrades: (params: {
    gradeTable: string;
  }) => apiClient.get('/v1/commission/regulation/employee-pay-rate/grades', { params }),

  /** 수수료계약업로드_수입 조회 */
  getContractUpload: (params?: {
    applyMonth?: string; storeCode?: string; employeeCode?: string;
    insuranceCompanyCode?: string; policyNumber?: string; insuranceType?: string;
  }) => apiClient.get('/v1/commission/regulation/contract-upload', { params }),

  /** 수수료규정등록(MCB) 지급규정등록 탭 */
  getRegulationMcbRegister: (params?: {
    storeCode?: string; insuranceCompanyType?: string; insuranceCompanyCode?: string;
    productInsuranceType?: string; employeeCode?: string; includeEnded?: boolean;
  }) => apiClient.get('/v1/commission/regulation/mcb/register', { params }),

  /** 수수료규정등록(MCB) 규정조회 탭 — positionCode: SY_HRCODE IS10 동적 로드 */
  getRegulationMcbView: (params?: {
    storeCode?: string; insuranceCompanyType?: string; insuranceCompanyCode?: string; positionCode?: string;
  }) => apiClient.get('/v1/commission/regulation/mcb/view', { params }),

  /** 수수료규정등록(MCB) 규정삭제 */
  deleteRegulationMcb: (seq: number) =>
    apiClient.delete(`/v1/commission/regulation/mcb/${seq}`),

  /** 수수료규정등록(MCB) 기존 호환 (수입기준 유지탭) */
  getRegulationMcb: (params?: {
    storeCode?: string; insuranceCompanyCode?: string; commissionPosition?: string; includeEnded?: boolean;
  }) => apiClient.get('/v1/commission/regulation/mcb', { params }),

  /** 수수료규정(수입기준) 환산 */
  getRegulationConversion: (params?: {
    storeCode?: string; branchCode?: string; subBranchCode?: string; insuranceCompanyCode?: string;
  }) => apiClient.get('/v1/commission/regulation/income/conversion', { params }),

  /** 수수료규정(수입기준) 환수 */
  getRegulationRefund: (params?: {
    storeCode?: string; branchCode?: string; subBranchCode?: string; insuranceCompanyCode?: string;
  }) => apiClient.get('/v1/commission/regulation/income/refund', { params }),

  /** 수수료규정(수입기준) 성과 */
  getRegulationPerformance: (params?: {
    storeCode?: string; branchCode?: string; subBranchCode?: string;
  }) => apiClient.get('/v1/commission/regulation/income/performance', { params }),

  /** 수수료규정(표준) */
  getRegulationStandard: (params?: {
    storeCode?: string; branchCode?: string; subBranchCode?: string;
    insuranceCompanyCode?: string; commissionPosition?: string;
  }) => apiClient.get('/v1/commission/regulation/standard', { params }),

  /** 사원지급율등록(표준) */
  getEmployeePayRateStd: (params?: {
    storeCode?: string; branchCode?: string; subBranchCode?: string; teamCode?: string;
    employeeCode?: string; insuranceCompanyType?: string; productType?: string;
  }) => apiClient.get('/v1/commission/regulation/employee-pay-rate-std', { params }),

  /** OV조직등록(표준) */
  getOvOrg: (params?: { storeCode?: string }) =>
    apiClient.get('/v1/commission/regulation/ov-org', { params }),

  /** 환수규정등록(표준) */
  getRefundStd: (params?: {
    storeCode?: string; branchCode?: string; subBranchCode?: string; insuranceCompanyCode?: string;
  }) => apiClient.get('/v1/commission/regulation/refund-std', { params }),

  /** 수수료계약업로드 엑셀 업로드 */
  uploadContractExcel: (formData: FormData) =>
    apiClient.post('/v1/commission/regulation/contract-upload/upload', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
      timeout: 300000, // 5분 (175K행 대량 업로드)
    }),

  /** 수수료계약업로드_수입 원본 조회 (SP: P_수수료계약업로드_수입_조회 동일 로직) */
  getContractUploadSearch: (params?: {
    applyMonth?: string; employeeCode?: string; policyNumber?: string; insuranceType?: string;
    registrar?: string;
  }) => apiClient.get('/v1/commission/regulation/contract-upload/search', { params }),

  /** TEST_수수료계약업로드_수입 조회 (테스트용) */
  getContractUploadTest: (params?: {
    applyMonth?: string; employeeCode?: string; policyNumber?: string; insuranceType?: string;
    registrar?: string;
  }) => apiClient.get('/v1/commission/regulation/contract-upload/test', { params }),

  /** 예외처리 엑셀 업로드 → TEST_Pay_수수료_예외처리2 */
  uploadExceptionExcel: (formData: FormData) =>
    apiClient.post('/v1/commission/regulation/exception-upload/upload', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
      timeout: 300000,
    }),

  /** TEST_Pay_수수료_예외처리2 조회 (테스트용) */
  getExceptionUploadTest: (params?: {
    applyMonth?: string; employeeCode?: string; exceptionType?: string; paymentDeductionItem?: string;
  }) => apiClient.get('/v1/commission/regulation/exception-upload/test', { params }),

  /** TEST_Pay_수수료_예외처리2 전체 삭제 */
  bulkDeleteException: () => apiClient.delete('/v1/commission/regulation/exception-upload/bulk-delete'),

  /** MCB 기유지지급액 엑셀 업로드 → TEST_수수료기유지지급액업로드 */
  uploadMaintenanceExcel: (formData: FormData) =>
    apiClient.post('/v1/commission/regulation/maintenance-upload/upload', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
      timeout: 300000,
    }),

  /** TEST_수수료기유지지급액업로드 조회 */
  getMaintenanceUploadTest: (params?: {
    applyMonth?: string; employeeCode?: string; insuranceCompanyCode?: string;
  }) => apiClient.get('/v1/commission/regulation/maintenance-upload/test', { params }),

  /** TEST_수수료기유지지급액업로드 전체 삭제 */
  bulkDeleteMaintenance: () =>
    apiClient.delete('/v1/commission/regulation/maintenance-upload/bulk-delete'),

  /** 시책 엑셀 업로드 → TEST_수수료기유지지급액업로드_시책 */
  uploadSichaekExcel: (formData: FormData) =>
    apiClient.post('/v1/commission/regulation/sichaek-upload/upload', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
      timeout: 300000,
    }),

  /** TEST_수수료기유지지급액업로드_시책 조회 */
  getSichaekUploadTest: (params?: {
    applyMonth?: string; employeeCode?: string; insuranceCompanyCode?: string;
  }) => apiClient.get('/v1/commission/regulation/sichaek-upload/test', { params }),

  /** TEST_수수료기유지지급액업로드_시책 전체 삭제 */
  bulkDeleteSichaek: () =>
    apiClient.delete('/v1/commission/regulation/sichaek-upload/bulk-delete'),

  /** 수수료집계 실행 (mode: ''=신규, '기존'=기존 차감방식) */
  executeCommissionCalc: (params: {
    closingDate: string; headquartersCode: string; registrar?: string; mode?: string;
  }) => apiClient.post('/v1/commission/regulation/commission-calc/execute', null, {
    params,
    timeout: 600000,
  }),

  /** 비교 조회: TEST_수수료상세_사원(신규) vs TEST_수수료상세_사원_기존(기존) */
  queryCompareResult: (params: { performanceMonth: string }) =>
    apiClient.get('/v1/commission/regulation/commission-calc/query-compare', { params }),

  /** 비교 조회: 특정 사원의 row 단위 diff */
  queryCompareEmployeeDetail: (params: { performanceMonth: string; employeeCode: string }) =>
    apiClient.get('/v1/commission/regulation/commission-calc/query-compare/employee-detail', { params }),

  /** TEST_수수료상세_사원 조회 (mode='기존' → TEST_수수료상세_사원_기존) */
  getCommissionDetailTest: (params?: {
    performanceMonth?: string; employeeCode?: string; mode?: string;
  }) => apiClient.get('/v1/commission/regulation/commission-calc/detail-test', { params }),

  /** TEST_수수료상세_사원 피벗 조회 (FC+OV 한 행 합침, 엑셀 다운로드용) */
  getCommissionDetailPivot: (params?: {
    performanceMonth?: string; mode?: string;
  }) => apiClient.get('/v1/commission/regulation/commission-calc/detail-pivot', { params }),

  /** TEST_수수료집계_사원 조회 (mode='기존' → TEST_수수료집계_사원_기존) */
  getCommissionSummaryTest: (params?: {
    performanceMonth?: string; employeeCode?: string; storeCode?: string; activeOnly?: string; mode?: string;
  }) => apiClient.get('/v1/commission/regulation/commission-calc/summary-test', { params }),

  /** TEST 테이블 전체 초기화 */
  clearTestTables: () => apiClient.post('/v1/commission/regulation/test-tables/clear'),

  /** TEST 테이블 개별 초기화 */
  clearSingleTestTable: (tableName: string) =>
    apiClient.post('/v1/commission/regulation/test-tables/clear-single', null, { params: { tableName } }),

  /** OV정률규정 조회 */
  getOvFlatRateRules: () => apiClient.get('/v1/commission/regulation/ov-flat-rate'),
  /** OV정률규정 등록 */
  createOvFlatRateRule: (body: Record<string, unknown>) =>
    apiClient.post('/v1/commission/regulation/ov-flat-rate', body),
  /** OV정률규정 수정 */
  updateOvFlatRateRule: (seq: number, body: Record<string, unknown>) =>
    apiClient.put(`/v1/commission/regulation/ov-flat-rate/${seq}`, body),
  /** OV정률규정 삭제 */
  deleteOvFlatRateRule: (seq: number) =>
    apiClient.delete(`/v1/commission/regulation/ov-flat-rate/${seq}`),

  /** 시책명세서(조직) — 조직별 GROUP BY 요약 */
  getSichaekOrgSummary: (params?: {
    performanceMonth?: string;
    performanceMonthTo?: string;
    storeCode?: string;
    employeeCode?: string;
    activeOnly?: string;
  }) => apiClient.get('/v1/commission/sichaek/org-summary', { params }),

  /** 시책명세서(조직) — 사원별 상세 (개별 계약 건) */
  getSichaekOrgDetail: (params: {
    performanceMonth: string;
    employeeCode: string;
  }) => apiClient.get('/v1/commission/sichaek/org-summary/detail', { params }),

  // ── Sichaek (시책) 건별 endpoints (/api/v1/commission/sichaek) ──

  /** 시책 수입 건별 조회 */
  getSichaekIncome: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    performanceMonthTo?: string;
    insuranceCompanyCode?: string;
    sichaekType?: string;
    employeeCode?: string;
    policyNumber?: string;
  }) => apiClient.get('/v1/commission/sichaek/income', { params }),

  /** 시책 지급 건별 조회 */
  getSichaekPayment: (params?: {
    storeCode?: string;
    paymentMonth?: string;
    paymentMonthTo?: string;
    insuranceCompanyCode?: string;
    sichaekType?: string;
    employeeCode?: string;
    policyNumber?: string;
    paymentStatus?: string;
  }) => apiClient.get('/v1/commission/sichaek/payment', { params }),

  /** 물품시책 관리 조회 */
  getGoodsSichaek: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    goodsType?: string;
    deliveryStatus?: string;
    employeeCode?: string;
    employeeName?: string;
  }) => apiClient.get('/v1/commission/sichaek/goods', { params }),

  /** 1200% 한도 검증 대상 계약 조회 (증권별 월납보험료·수수료 항목 포함) */
  getRule1200Contracts: (params?: {
    storeCode?: string;
    startMonth?: string;
    endMonth?: string;
    insuranceCompanyCode?: string;
  }) => apiClient.get('/v1/commission/rule-1200', { params }),
};
