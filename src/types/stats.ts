export interface DailyReport {
  reportDate?: string;
  totalContracts?: number;
  totalPremium?: number;
}

export interface DailyReportByPerson {
  businessUnit?: string;
  headquarters?: string;
  branch?: string;
  center?: string;
  team?: string;
  employeeName?: string;
  // 전체
  totalCount?: number;
  totalMonthlyPremium?: number;
  totalPremium?: number;
  totalConverted?: number;
  totalAdjusted?: number;
  // 보장
  protectionCount?: number;
  protectionMonthlyPremium?: number;
  protectionPremium?: number;
  // 저축
  savingsCount?: number;
  savingsMonthlyPremium?: number;
  savingsPremium?: number;
  // 장기
  longTermCount?: number;
  longTermMonthlyPremium?: number;
  longTermPremium?: number;
  // 일반
  generalCount?: number;
  generalMonthlyPremium?: number;
  generalPremium?: number;
  // 기타
  etcCount?: number;
  etcMonthlyPremium?: number;
  etcPremium?: number;
}

export interface DailyReportByOrg {
  businessUnit?: string;
  headquarters?: string;
  branch?: string;
  center?: string;
  team?: string;
  headCount?: number;
  // 전체
  totalCount?: number;
  totalMonthlyPremium?: number;
  totalPremium?: number;
  totalConverted?: number;
  totalAdjusted?: number;
  // 보장
  protectionCount?: number;
  protectionMonthlyPremium?: number;
  protectionPremium?: number;
  // 저축
  savingsCount?: number;
  savingsMonthlyPremium?: number;
  savingsPremium?: number;
  // 장기
  longTermCount?: number;
  longTermMonthlyPremium?: number;
  longTermPremium?: number;
  // 일반
  generalCount?: number;
  generalMonthlyPremium?: number;
  generalPremium?: number;
  // 기타
  etcCount?: number;
  etcMonthlyPremium?: number;
  etcPremium?: number;
}

export interface DailyReportDetail {
  policyNo?: string;
  collectorName?: string;
  insurerName?: string;
  productName?: string;
  productType?: string;
  monthlyPremium?: number;
  paidPremium?: number;
  convertedPremium?: number;
  adjustedConverted?: number;
  paymentMethod?: string;
  contractDate?: string;
  expiryDate?: string;
  contractStatus?: string;
  contractor?: string;
  division?: string;
  headquarters?: string;
}

export interface InsuranceMetrics {
  count?: number;
  monthlyPremium?: number;
  firstPremium?: number;
  converted?: number;
}

export interface InsuranceStatus {
  businessUnit?: string;
  headquarters?: string;
  branch?: string;
  center?: string;
  team?: string;
  employeeCode?: string;
  employeeName?: string;
  totalCount?: number;
  totalMonthlyPremium?: number;
  totalFirstPremium?: number;
  totalConverted?: number;
  insuranceData?: Record<string, InsuranceMetrics>;
}

export interface DeptRanking {
  rank?: number;
  businessUnit?: string;
  headquarters?: string;
  branch?: string;
  center?: string;
  employeeCode?: string;
  employeeName?: string;
  totalPremium?: number;
  totalConverted?: number;
  lifeCount?: number;
  lifeMonthlyPremium?: number;
  lifeFirstPremium?: number;
  lifeMonthlyInsurance?: number;
  lifeConverted?: number;
  nonLifeCount?: number;
  nonLifeMonthlyPremium?: number;
  nonLifeFirstPremium?: number;
  nonLifeMonthlyInsurance?: number;
  nonLifeConverted?: number;
  autoCount?: number;
  autoMonthlyPremium?: number;
  autoFirstPremium?: number;
  generalCount?: number;
  generalMonthlyPremium?: number;
  generalFirstPremium?: number;
}

export interface InsuranceRanking {
  rank?: number;
  insuranceCompanyCode?: string;
  insuranceCompanyName?: string;
  contractCount?: number;
  monthlyPremium?: number;
  firstPremium?: number;
  shareRate?: number;
  totalPremium?: number;
  prevContractCount?: number;
  prevMonthlyPremium?: number;
  prevFirstPremium?: number;
  countChange?: number;
  monthlyPremiumChange?: number;
  firstPremiumChange?: number;
}

export interface MonthlyPerformance {
  performanceMonth?: string;
  contractCount?: number;
  totalPremium?: number;
  conversionPremium?: number;
  monthlyPremium?: number;
  firstPremium?: number;
  insuranceData?: Record<string, InsuranceMetrics>;
}

/** 업적총괄 서버 집계 행 */
export interface PerformanceSummaryRow {
  buName: string;
  hqName: string;
  brName: string;
  ctName: string;
  tmName: string;
  storeName: string;
  employeeCode?: string;
  employeeName?: string;
  headCountTotal: number;
  headCountActive: number;
  activeRate: string;
  lifeCount: number; lifeMonthlyPremium: number; lifeFirstPremium: number; lifeMonthlyInsurance: number;
  nonLifeCount: number; nonLifeMonthlyPremium: number; nonLifeFirstPremium: number; nonLifeMonthlyInsurance: number;
  autoCount: number; autoPremium: number;
  generalCount: number; generalPremium: number;
}

export interface PerformanceSummary {
  businessUnit?: string;
  headCountTotal?: number;
  headCountActive?: number;
  activeRate?: number;
  // 생보
  lifeCount?: number;
  lifeMonthlyPremium?: number;
  lifeFirstPremium?: number;
  lifeMonthlyInsurance?: number;
  lifeWholeLife?: number;
  lifeProtection?: number;
  lifeCi?: number;
  lifeExecutive?: number;
  lifeTerm?: number;
  lifeAnnuity?: number;
  lifeAnnuitySavings?: number;
  lifeVariableWholeLife?: number;
  lifeVul?: number;
  lifeVa?: number;
  // 손보
  nonLifeCount?: number;
  nonLifeMonthlyPremium?: number;
  nonLifeFirstPremium?: number;
  nonLifeMonthlyInsurance?: number;
  nonLifeProtection?: number;
  nonLifeAnnuity?: number;
  nonLifeProperty?: number;
  nonLifeSavings?: number;
  // 자동차
  autoCount?: number;
  autoPremium?: number;
  // 일반
  generalCount?: number;
  generalPremium?: number;
}
