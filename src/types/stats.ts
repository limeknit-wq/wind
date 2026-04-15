export interface DailyReport {
  reportDate?: string;
  totalContracts?: number;
  totalPremium?: number;
}

export interface DailyReportByPerson {
  employeeNo?: string;
  employeeName?: string;
  storeCode?: string;
  orgName?: string;
  salaryType?: string;
  appointDate?: string;
  convertedMonths?: number;
  collectionCount?: number;
  collectionPremium?: number;
  collectionConvertedPremium?: number;
  collectionAdjustedConverted?: number;
  maintenanceCount?: number;
  maintenancePremium?: number;
  maintenanceConvertedPremium?: number;
  maintenanceAdjustedConverted?: number;
  totalConvertedPremium?: number;
  totalAdjustedConverted?: number;
}

export interface DailyReportByOrg {
  storeCode?: string;
  orgName?: string;
  headCount?: number;
  collectionCount?: number;
  collectionPremium?: number;
  collectionConvertedPremium?: number;
  collectionAdjustedConverted?: number;
  maintenanceCount?: number;
  maintenancePremium?: number;
  maintenanceConvertedPremium?: number;
  maintenanceAdjustedConverted?: number;
  totalConvertedPremium?: number;
  totalAdjustedConverted?: number;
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
