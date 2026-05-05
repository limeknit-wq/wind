import apiClient from './client';
import type {
  Transfer,
  TransferAccount,
  TransferClose,
  SeizureManagement,
  ProfitLoss,
  ProfitLossCommission,
  ProfitLossSCh,
  BranchDeduct,
  YearBizResult,
  DivisionPremium,
  DivisionDeduct,
  PageResponse,
} from '../types';

export const accountingApi = {
  // ── Transfer endpoints (/api/v1/accounting/transfer) ──

  /** FC계좌이체 목록 조회 */
  getTransfers: (params?: {
    storeCode?: string;
    accyymm?: string;
    cdDept?: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
    teamCode?: string;
    noEmp?: string;
    nmKorname?: string;
    ynSend?: string;
    excludePayment?: string;
    page?: number;
    size?: number;
  }) => apiClient.get<PageResponse<Transfer>>('/v1/accounting/transfer', { params }),

  /** FC계좌 상세 조회 (사원코드 기준) */
  getAccount: (noEmp: string) =>
    apiClient.get<TransferAccount>(`/v1/accounting/transfer/account/${noEmp}`),

  /** 이체마감 조회 (업적년월) */
  getTransferClose: (params: {
    storeCode?: string;
    accyymm: string;
  }) => apiClient.get<TransferClose[]>('/v1/accounting/transfer/close', { params }),

  /** FP입금계좌 목록 조회 */
  getFpAccounts: (params?: {
    storeCode?: string;
  }) => apiClient.get('/v1/accounting/transfer/fp-account', { params }),

  /** FC계좌이체 (최종 인별 지급 파일) */
  getFcTransfer: (params?: {
    storeCode?: string;
    performanceMonth?: string;
    holdStatus?: string;
    excludeRetired?: string;
    employeeCode?: string;
    employeeName?: string;
  }) => apiClient.get('/v1/accounting/transfer/fc-transfer', { params }),

  // ── Hold Person endpoints (/api/v1/accounting/hold-persons) ──

  /** 보류자 목록 조회 */
  getHoldPersons: (params?: {
    storeCode?: string;
    baseMonth?: string;
    employeeCode?: string;
    seizureStatus?: string;
    seizureType?: string;
  }) => apiClient.get<SeizureManagement[]>('/v1/accounting/hold-persons', { params }),

  /** 보류 설정 (압류상태를 '압류'로 변경) */
  holdPerson: (employeeCode: string, params: {
    baseMonth: string;
    caseNumber: string;
    seizureSerialNumber: number;
  }) => apiClient.post<void>(`/v1/accounting/hold-persons/${employeeCode}/hold`, null, { params }),

  /** 보류 해제 (압류상태를 '해제'로 변경) */
  releasePerson: (employeeCode: string, params: {
    baseMonth: string;
    caseNumber: string;
    seizureSerialNumber: number;
  }) => apiClient.post<void>(`/v1/accounting/hold-persons/${employeeCode}/release`, null, { params }),

  // ── Profit Loss endpoints (/api/v1/accounting/profit-loss) ──

  /** 사업단 손익 조회 */
  getProfitLoss: (params: {
    storeCode?: string;
    performanceMonth: string;
    branchCode?: string;
  }) => apiClient.get<ProfitLoss[]>('/v1/accounting/profit-loss', { params }),

  /** 사업단 손익 수수료 조회 */
  getProfitLossCommission: (params: {
    storeCode?: string;
    performanceMonth: string;
    branchCode?: string;
  }) => apiClient.get<ProfitLossCommission[]>('/v1/accounting/profit-loss/commission', { params }),

  /** 사업단 손익 시책 조회 */
  getProfitLossPolicy: (params: {
    storeCode?: string;
    performanceMonth: string;
    branchCode?: string;
  }) => apiClient.get<ProfitLossSCh[]>('/v1/accounting/profit-loss/policy', { params }),

  /** 지사공제 조회 */
  getBranchDeduct: (params: {
    storeCode?: string;
    accyymm: string;
    cdDept?: string;
  }) => apiClient.get<BranchDeduct[]>('/v1/accounting/profit-loss/branch-deduct', { params }),

  /** 지사 연간 사업실적 조회 */
  getYearBizResult: (params: {
    storeCode?: string;
    accyyyy: string;
    cdBranch?: string;
  }) => apiClient.get<YearBizResult[]>('/v1/accounting/profit-loss/year-biz-result', { params }),

  /** 사업단 보험료정산 조회 */
  getDivisionPremiumAccount: (params: {
    storeCode?: string;
    accyymm: string;
    cdDivision?: string;
  }) => apiClient.get<DivisionPremium[]>('/v1/accounting/profit-loss/division-premium', { params }),

  /** 사업단 공제정산 조회 */
  getDivisionDeductAccount: (params: {
    storeCode?: string;
    accyymm: string;
    cdDivision?: string;
  }) => apiClient.get<DivisionDeduct[]>('/v1/accounting/profit-loss/division-deduct', { params }),

  // ── Cash Statement endpoints (/api/v1/accounting/cash) ──

  /** 시재표 은행거래내역 조회 */
  getCashStatements: (params?: {
    accyymm?: string;
    storeCode?: string;
    transactionCategory?: string;
  }) => apiClient.get('/v1/accounting/cash/statement', { params }),

  /** 시재표 기타거래내역 조회 */
  getCashStatementEtc: (params?: {
    accyymm?: string;
    storeCode?: string;
  }) => apiClient.get('/v1/accounting/cash/statement-etc', { params }),

  /** 시재표 당기순이익 (결산의견서) 조회 */
  getCashStatementDGSOO: (params?: {
    performanceMonth?: string;
    storeCode?: string;
  }) => apiClient.get('/v1/accounting/cash/dgsoo', { params }),

  /** 현금출납부 일일 조회 */
  getCashDaily: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    transactionType?: string;
  }) => apiClient.get('/v1/accounting/cash/daily', { params }),

  // ── Tax Invoice endpoints (/api/v1/accounting/tax-invoice) ──

  /** 발행의뢰서 (확정신고 계산서) 조회 */
  getDeclarationGSS: (params?: {
    confirmedMonth?: string;
    storeCode?: string;
  }) => apiClient.get('/v1/accounting/tax-invoice/declaration', { params }),

  /** 세금계산서 (대금청구서) 조회 */
  getDeclarationTaxGSS: (params?: {
    confirmedMonth?: string;
    storeCode?: string;
    category?: string;
  }) => apiClient.get('/v1/accounting/tax-invoice/tax-declaration', { params }),

  // ── Salary endpoints (/api/v1/accounting/salary) ──

  /** FC소득내역 (급여) 조회 */
  getSalaryPay: (params?: {
    storeCode?: string;
    payYymm?: string;
    cdDept?: string;
    headquartersCode?: string;
    branchCode?: string;
    subBranchCode?: string;
  }) => apiClient.get('/v1/accounting/salary/pay', { params }),
};
