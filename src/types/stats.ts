export interface DailyReport {
  reportDate?: string;
  totalContracts?: number;
  totalPremium?: number;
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
