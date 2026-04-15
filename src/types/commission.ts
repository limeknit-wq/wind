export interface CommissionSummaryEmployee {
  performanceMonth?: string;
  employeeCode?: string;
  headquartersCode?: string;
  branchCode?: string;
  subBranchCode?: string;
  centerCode?: string;
  teamCode?: string;
  paymentType?: string;
  newContractCount?: number;
  newContractPremium?: number;
  maintenanceContractCount?: number;
  maintenanceContractPremium?: number;
  cancellationCount?: number;
  paidCommission?: number;
  refundCommission?: number;
  otherPaymentDeductionPreTaxCount?: number;
  otherPaymentPreTax?: number;
  otherDeductionPreTax?: number;
  otherPaymentPreTaxGoods?: number;
  preTaxPayment?: number;
  incomeTax?: number;
  residentTax?: number;
  vatTax?: number;
  afterTaxPayment?: number;
  otherPaymentDeductionAfterTaxCount?: number;
  otherPaymentAfterTax?: number;
  otherDeductionAfterTax?: number;
  holdPayment?: number;
  heldPayment?: number;
  actualPayment?: number;
  previousMonthUnrecoveredBalance?: number;
  currentMonthRefundAmount?: number;
  currentMonthUnrecoveredBalance?: number;
  remarks?: string;
}

export interface CommissionDetailEmployee {
  performanceMonth?: string;
  employeeCode?: string;
  headquartersCode?: string;
  branchCode?: string;
  subBranchCode?: string;
  centerCode?: string;
  teamCode?: string;
  commissionName?: string;
  partnerCompany?: string;
  policyNumber?: string;
  installment?: number;
  commissionType?: string;
  paymentType?: string;
  commissionAggregationType?: string;
  collectionEmployeeCode?: string;
  productCategory?: string;
  paymentMethod?: string;
  productName?: string;
  paidPremium?: number;
  convertedPremium?: number;
  paymentRate?: number;
  paymentAmount?: number;
  previousPaymentDate?: string;
  closingType?: string;
  commissionTypeName?: string;
  contractor?: string;
  contractDate?: string;
  productInsuranceType?: string;
  settlementMonthPremium?: number;
  accumulationType?: string;
  remarks?: string;
  contractStatus?: string;
  basePaymentRate?: number;
  excelRemarks?: string;
}

export interface PayPaymentByItem {
  payment?: string;
  commissionCode?: string;
  employeeCode?: string;
  contributorEmployeeCode?: string;
  insuranceCompanyCode?: string;
  commissionName?: string;
  category?: string;
  paymentAmount?: number;
  paymentRate?: number;
  remarks?: string;
}

export interface PayPaymentByPolicy {
  payment?: string;
  commissionCode?: string;
  employeeCode?: string;
  insuranceCompanyCode?: string;
  policyNumber?: string;
  contractStatus?: string;
  installment?: number;
  commissionName?: string;
  paymentAmount?: number;
  paymentRate?: number;
  maintenancePaymentRate?: number;
  remarks?: string;
}

export interface CommissionPaymentBranchDetail {
  performanceMonth?: string;
  employeeCode?: string;
  commissionAlt?: number;
  previousMonthUnrecoveredBalance?: number;
  achievementCommission2?: number;
  commission3?: number;
  taxDeduction?: number;
  taxDeduction2?: number;
  taxDeduction3?: number;
  taxDeduction4?: number;
  etc?: number;
  etc2?: number;
  commission?: number;
  incomeTax?: number;
  residentTax?: number;
  paymentAmount?: number;
  etc3?: number;
  etc4?: number;
  accounting?: number;
  accumulation?: number;
  commission2?: number;
  paymentAmount2?: number;
  actualPayment?: number;
  branchCodeClosing?: string;
  closing?: string;
  remarks?: string;
}

export interface CommissionAccumulation {
  accumulationDate?: string;
  employeeCode?: string;
  accumulationType?: string;
  headquartersCode?: string;
  preTaxTotalPayment?: number;
  accumulationTargetAmount?: number;
  amount?: number;
  repaymentDate?: string;
  remarks?: string;
}

export interface UnrecoveredMaster {
  unrecoveredDate?: string;
  employeeCode?: string;
  headquartersCode?: string;
  previousDayAmount?: number;
  refundAmount?: number;
  currentDayAmount?: number;
  remarks?: string;
}
