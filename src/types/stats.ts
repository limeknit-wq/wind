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

export interface InsuranceStatus {
  insuranceCompanyCode?: string;
  insuranceCompanyName?: string;
  contractCount?: number;
  totalPremium?: number;
}

export interface DeptRanking {
  rank?: number;
  deptCode?: string;
  deptName?: string;
  contractCount?: number;
  totalPremium?: number;
}

export interface InsuranceRanking {
  rank?: number;
  insuranceCompanyCode?: string;
  insuranceCompanyName?: string;
  contractCount?: number;
  totalPremium?: number;
}

export interface MonthlyPerformance {
  performanceMonth?: string;
  contractCount?: number;
  totalPremium?: number;
  conversionPremium?: number;
}

export interface PerformanceSummary {
  totalContractCount?: number;
  totalPremium?: number;
  monthlyAvgPremium?: number;
}
