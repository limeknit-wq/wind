import apiClient from './client';
import type {
  ContractMaster,
  ContractMasterGa,
  ContractStatusHistory,
  ContractMasterEndorsement,
  CollectionInfo,
  ContractSGMaster,
  CollectionNumberManagement,
  ContractDOTUploadStatus2,
  PageResponse,
} from '../types';

export const contractApi = {
  // ── Contract endpoints (/api/v1/contract/contracts) ──

  /** 계약마스터 목록 조회 (다중 필터) - 계약현황(본사/조직/사업단) */
  getContracts: (params?: {
    insuranceCompanyCode?: string;
    policyNumber?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    contractStatus?: string;
    contractorName?: string;
    insuredName?: string;
    recruitEmployeeCode?: string;
    collectionEmployeeCode?: string;
    contractType?: string;
    insuranceTypeCode?: string;
    productGroup?: string;
    storeCode?: string;
    collectionStatus?: string;
    contractTransferType?: string;
    paymentMethod?: string;
    lastPaymentMonthFrom?: string;
    lastPaymentMonthTo?: string;
    managementMode?: string;
    employeeStatus?: string;
    includeClosedDismissed?: boolean;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<ContractMaster>>('/v1/contract/contracts', { params }),

  /** 계약마스터_GA 목록 조회 (다중 필터) */
  getContractsGa: (params?: {
    partnerCompany?: string;
    policyNumber?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    contractStatus?: string;
    contractor?: string;
    insured?: string;
    recruitEmployeeCode?: string;
    collectionEmployeeCode?: string;
    contractType?: string;
    insuranceTypeCode?: string;
    productCategory?: string;
    storeCode?: string;
    paymentMethod?: string;
    collectionStatus?: string;
    includeClosedDismissed?: boolean;
    simpleRegistrationOnly?: boolean;
    productName?: string;
    productCode?: string;
    contractorPhone?: string;
    birthDate?: string;
    recruitEmployeeName?: string;
    collectionEmployeeName?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<ContractMasterGa>>('/v1/contract/contracts/ga', { params }),

  /** 계약마스터 단건 조회 (보험사코드 + 증권번호) */
  getContract: (insuranceCompanyCode: string, policyNumber: string) =>
    apiClient.get<ContractMaster>(`/v1/contract/contracts/${insuranceCompanyCode}/${policyNumber}`),

  /** 계약마스터_GA 단건 조회 (계약코드) */
  getContractGa: (contractCode: number) =>
    apiClient.get<ContractMasterGa>(`/v1/contract/contracts/ga/${contractCode}`),

  /** 계약 등록 */
  registerContract: (data: Partial<ContractMaster>) =>
    apiClient.post<ContractMaster>('/v1/contract/contracts', data),

  /** 계약_GA 등록 */
  registerContractGa: (data: Partial<ContractMasterGa>) =>
    apiClient.post<ContractMasterGa>('/v1/contract/contracts/ga', data),

  /** 계약상태이력 조회 */
  getStatusHistories: (insuranceCompanyCode: string, policyNumber: string) =>
    apiClient.get<ContractStatusHistory[]>(`/v1/contract/contracts/${insuranceCompanyCode}/${policyNumber}/status-history`),

  /** 계약마스터_배서 조회 (보험사코드 + 증권번호) */
  getEndorsements: (insuranceCompanyCode: string, policyNumber: string) =>
    apiClient.get<ContractMasterEndorsement[]>(`/v1/contract/contracts/${insuranceCompanyCode}/${policyNumber}/endorsements`),

  /** 계약마스터_배서_GA 조회 (계약코드 기준) */
  getEndorsementsByContractCode: (contractCode: number) =>
    apiClient.get<ContractMasterEndorsement[]>(`/v1/contract/contracts/ga/${contractCode}/endorsements`),

  /** 쉐어목록 조회 (계약등록 사업단 - 상세 내 쉐어탭) */
  getSharesByContractCode: (contractCode: number) =>
    apiClient.get(`/v1/contract/contracts/ga/${contractCode}/shares`),

  /** 납입이력 조회 (계약등록 사업단 - 상세 내 납입탭) */
  getPaymentHistory: (params?: {
    insuranceCompanyCode?: string;
    policyNumber?: string;
  }) => apiClient.get('/v1/contract/contracts/ga/payment-history', { params }),

  // ── Collection endpoints (/api/v1/contract/collections) ──

  /** 수금계약조회 - 수납정보 목록 조회 */
  getCollections: (params?: {
    storeCode?: string;
    lastPaymentMonth?: string;
    insuranceTypeCode?: string;
    insuranceCompanyCode?: string;
    policyNumber?: string;
    contractStatus?: string;
    contractorName?: string;
    insuredName?: string;
    recruitEmployeeCode?: string;
    collectionEmployeeCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<CollectionInfo>>('/v1/contract/collections', { params }),

  /** 수금마스터 조회 */
  getCollectionMasters: (params?: {
    storeCode?: string;
    insuranceCompanyCode?: string;
    policyNumber?: string;
    contractorName?: string;
    contractStatus?: string;
    dateFrom?: string;
    dateTo?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<ContractSGMaster>>('/v1/contract/collections/masters', { params }),

  /** 수금마스터 단건 조회 (보험사코드 + 증권번호) */
  getCollectionMasterByPolicy: (insuranceCompanyCode: string, policyNumber: string) =>
    apiClient.get<ContractSGMaster>(`/v1/contract/collections/masters/${insuranceCompanyCode}/${policyNumber}`),

  /** 증번관리 목록 조회 */
  getCollectionNumbers: (params?: {
    storeCode?: string;
    performanceMonth?: string;
  }) => apiClient.get<CollectionNumberManagement[]>('/v1/contract/collections/number-management', { params }),

  // ── Contract Closing endpoints (/api/v1/contract/closing) ──

  /** 신계약마감 조회 - 계약마스터 기준 */
  getNewContractClosing: (params?: {
    insuranceCompanyCode?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    contractStatus?: string;
    collectionStatus?: string;
    recruitEmployeeCode?: string;
    collectionEmployeeCode?: string;
    contractType?: string;
    insuranceTypeCode?: string;
    policyNumber?: string;
    contractorName?: string;
    insuredName?: string;
    storeCode?: string;
    managementMode?: string;
    closingType?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<ContractMaster>>('/v1/contract/closing/new-contract', { params }),

  /** 신계약마감 조회 - 계약마스터_GA 기준 */
  getNewContractClosingGa: (params?: {
    partnerCompany?: string;
    contractDateFrom?: string;
    contractDateTo?: string;
    contractStatus?: string;
    recruitEmployeeCode?: string;
    contractType?: string;
    insuranceTypeCode?: string;
    storeCode?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<ContractMasterGa>>('/v1/contract/closing/new-contract/ga', { params }),

  // ── Sub-menu endpoints (/api/v1/contract/) ──

  /** 쉐어현황 (사업단 메뉴) */
  getShareStatus: (params?: {
    storeCode?: string;
    employeeCode?: string;
  }) => apiClient.get('/v1/contract/share-status', { params }),

  /** 미유지(연체/실효) */
  getOverdueLapsed: (params?: {
    storeCode?: string;
    insuranceTypeCode?: string;
    insuranceCompanyCode?: string;
    collectionStatus?: string;
    employeeCode?: string;
    policyNumber?: string;
    contractMonthFrom?: string;
    contractMonthTo?: string;
    lastPaymentMonthFrom?: string;
    lastPaymentMonthTo?: string;
    contractorName?: string;
    insuredName?: string;
    productCategory?: string;
    installmentFrom?: string;
    installmentTo?: string;
  }) => apiClient.get('/v1/contract/overdue-lapsed', { params }),

  /** 보험상품비교 확인서출력 */
  getInsuranceComparison: (params?: {
    startDate?: string;
    endDate?: string;
    insuranceCompanyCode?: string;
    contractorName?: string;
    productName?: string;
    storeCode?: string;
    employeeCode?: string;
  }) => apiClient.get('/v1/contract/insurance-comparison', { params }),

  /** 수금이관 조회 */
  getCollectionTransfer: (params?: {
    storeCode?: string;
    transferDateFrom?: string;
    transferDateTo?: string;
    sentEmployeeCode?: string;
    receivedEmployeeCode?: string;
    transferType?: string;
    transferReason?: string;
    orgCriteria?: string;
  }) => apiClient.get('/v1/contract/collection-transfer', { params }),

  /** 유지율(확정) FP별 */
  getRetentionRate: (params?: {
    storeCode?: string;
    employeeCode?: string;
    employeeName?: string;
    calculationMonth?: string;
    insuranceCompanyCode?: string;
    insuranceTypeCode?: string;
    employmentStatus?: string;
    personnelAttentionStatus?: string;
    searchCriteria?: string;
  }) => apiClient.get('/v1/contract/retention-rate', { params }),

  /** 유지율(고액) FP별 */
  getRetentionRateHigh: (params?: {
    storeCode?: string;
    employeeCode?: string;
    employeeName?: string;
    calculationMonth?: string;
    insuranceCompanyCode?: string;
    insuranceTypeCode?: string;
    employmentStatus?: string;
    personnelAttentionStatus?: string;
    searchCriteria?: string;
  }) => apiClient.get('/v1/contract/retention-rate-high', { params }),

  // ── Data Upload endpoints (/api/v1/contract/data-upload) ──

  /** 메가넷 업로드 현황 조회 */
  getUploadStatus: () =>
    apiClient.get<ContractDOTUploadStatus2[]>('/v1/contract/data-upload/status'),

  // ── Insurance Comparison endpoints (/api/v1/contract/insurance-comparison) ──

  /** 상품비교공시 확인서 계약매칭 조회 */
  getConfirmationMatches: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    insuranceCompanyCode?: string;
    matchStatus?: string;
    contractorName?: string;
    policyNumber?: string;
    employeeCode?: string;
  }) => apiClient.get('/v1/contract/insurance-comparison/match', { params }),

  /** 상품비교공시 확인서 통계 조회 (조직별 집계) */
  getConfirmationStats: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    insuranceType?: string;
    orgCriteria?: string;
  }) => apiClient.get('/v1/contract/insurance-comparison/stats', { params }),
};
