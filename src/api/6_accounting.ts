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
    employeeName?: string;
    holdType?: string;
  }) => apiClient.get('/v1/accounting/hold-persons', { params }),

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
  getProfitLoss: (params?: {
    businessUnit?: string;
    startDate?: string;
    endDate?: string;
    netIncomeMonth?: string;
    storeCode?: string;
    performanceMonth?: string;
    branchCode?: string;
  }) => apiClient.get('/v1/accounting/profit-loss', { params }),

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

  /** 시재표 통장시재표 조회 */
  getCashStatements: (params?: {
    accyymm?: string;
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    accountNumber?: string;
    accountSubject?: string;
    voucherType?: string;
  }) => apiClient.get('/v1/accounting/cash/statement', { params }),

  /** 시재표 업로드통계 조회 */
  getCashStatementUploadStats: (params?: {
    accyymm?: string;
    storeCode?: string;
  }) => apiClient.get('/v1/accounting/cash/statement/upload-stats', { params }),

  /** 시재표(기타) 기타거래내역 조회 */
  getCashStatementEtc: (params?: {
    accyymm?: string;
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    accountSubject?: string;
  }) => apiClient.get('/v1/accounting/cash/statement-etc', { params }),

  /** 시재표(기타) 업로드통계 조회 */
  getCashStatementEtcUploadStats: (params?: {
    accyymm?: string;
    storeCode?: string;
  }) => apiClient.get('/v1/accounting/cash/statement-etc/upload-stats', { params }),

  /** 현금출납부 일일 조회 */
  getCashDaily: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    transactionType?: string;
  }) => apiClient.get('/v1/accounting/cash/daily', { params }),

  // ── Tax Invoice endpoints (/api/v1/accounting/tax-invoice) ──

  /** 전자(세금)계산서 본사업로드 조회 */
  getTaxInvoiceHq: (params?: {
    confirmedMonth?: string;
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    invoiceType?: string;
  }) => apiClient.get('/v1/accounting/tax-invoice/hq', { params }),

  /** 전자(세금)계산서 사업단업로드 조회 */
  getTaxInvoiceBu: (params?: {
    confirmedMonth?: string;
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    invoiceType?: string;
  }) => apiClient.get('/v1/accounting/tax-invoice/bu', { params }),

  /** 전자(세금)계산서 종이계산서 조회 */
  getTaxInvoicePaper: (params?: {
    confirmedMonth?: string;
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    invoiceType?: string;
  }) => apiClient.get('/v1/accounting/tax-invoice/paper', { params }),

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

  // ── Corp Card endpoints (/api/v1/accounting/corp-card) ──

  /** 법인카드 목록 조회 */
  getCorpCards: (params?: {
    storeCode?: string;
    cardCompany?: string;
    cardStatus?: string;
    holderName?: string;
    cardNumber?: string;
  }) => apiClient.get('/v1/accounting/corp-card/cards', { params }),

  /** 법인카드 사용내역 조회 */
  getCorpCardUsages: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    cardNumber?: string;
    holderName?: string;
    approvalStatus?: string;
    merchantName?: string;
  }) => apiClient.get('/v1/accounting/corp-card/usages', { params }),

  /** 지출/공제 내역 조회 */
  getExpenses: (params?: {
    storeCode?: string;
    startDate?: string;
    endDate?: string;
    expenseType?: string;
    accountSubject?: string;
    deductionType?: string;
    employeeCode?: string;
  }) => apiClient.get('/v1/accounting/corp-card/expenses', { params }),
};
