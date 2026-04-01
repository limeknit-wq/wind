export interface RiskHighAmountLapse {
  baseMonth?: string;
  insuranceCompanyCode?: string;
  policyNumber?: string;
  relatedEmployeeCode?: string;
  progressStatus?: string;
  ContractYn?: string;
  Yn?: string;
  ExtractionResult?: string;
  ContractYn2?: string;
  ContractStatus?: string;
  colUnnamed?: string;
  colUnnamed2?: number;
  rMSGrade?: string;
  FileName?: string;
  colUnnamed3?: string;
  PreviousMonthMaintenanceYn?: string;
  previousMonthMaintenanceYn?: string;
}

export interface RiskDuplicateContract {
  baseMonth?: string;
  relatedEmployeeCode?: string;
  Yn?: string;
  PreviousMonth_Count?: number;
  PreviousMonth_Premium?: number;
  PreviousMonth_Count2?: number;
  PreviousMonth_Premium2?: number;
  currentMonth_Count?: number;
  currentMonth_Premium?: number;
  Count?: number;
  Premium?: number;
  Count2?: number;
  Premium2?: number;
  Count3?: number;
  Premium3?: number;
  CountRate?: number;
  PremiumRate?: number;
  guaranteeInsurance?: number;
  rMSGrade?: string;
}

export interface RiskSelfContract {
  baseMonth?: string;
  employeeCode?: string;
  registration?: string;
  insuranceCompanyCode?: string;
  policyNumber?: string;
  Registration?: string;
  remarks?: string;
}

export interface RiskInactiveAgent {
  baseMonth?: string;
  relatedEmployeeCode?: string;
  col3?: string;
  col32?: string;
  col33?: string;
  col6?: string;
  col62?: string;
  col63?: string;
  progressStatus?: string;
  Yn?: string;
  Registration?: string;
  Count_CurrentMonth?: number;
  Count_M1?: number;
  Count_M2?: number;
  Count_M3?: number;
  Count_M4?: number;
  Count_M5?: number;
  Count_M6?: number;
}

export interface RiskMonthEndConcentrated {
  performanceMonth?: string;
  category?: string;
  employeeCode?: string;
  insuranceCompanyCode?: string;
  insuranceTypeCode?: string;
  newContractCount?: number;
  newContractPremium?: number;
  countRate?: number;
  premiumRate?: number;
  Count?: number;
  Premium?: number;
  Count2?: number;
  Premium2?: number;
  Count3?: number;
  Premium3?: number;
}

export interface Sanction {
  serialNumber?: number;
  receptionDate?: string;
  colUnnamed?: string;
  Classification?: string;
  Detail?: string;
  sanctionCategory?: string;
  sanctionDetailType?: string;
  relatedEmployeeCode?: string;
  remarks?: string;
}

export interface Complaint {
  Number?: number;
  colUnnamed?: string;
  progressStatus?: string;
  colUnnamed2?: string;
  complaintCategory?: string;
  complaintType_Classification?: string;
  complaintType_Classification2?: string;
  complaint?: string;
  Content?: string;
  relatedEmployeeCode?: string;
  policyNumber?: string;
  EmployeeCode?: string;
  Name?: string;
  colUnnamed3?: string;
  processingResult?: string;
  DateValue?: string;
  remarks?: string;
  complaintType_Detail?: string;
  Manager?: string;
  Document?: string;
  processingContent?: string;
  processing?: string;
  colUnnamed4?: string;
  RegisterDate?: string;
  DocumentAttachmentFilePath?: string;
  processingAttachmentFilePath?: string;
  AttachmentFilePath?: string;
}

export interface InsuranceCompanyComplaint {
  EmployeeCode?: string;
  serialNumber?: number;
  receptionDate?: string;
  HeadquartersCode?: string;
  SubBranchCode?: string;
  TeamCode?: string;
  EmployeeName?: string;
  processingCategory?: string;
  complaintCategory?: string;
  complaintType_Classification?: string;
  complaintType_Classification2?: string;
  complaintContent?: string;
  refundAmount?: number;
  insuranceCompanyCode?: string;
  policyNumber?: string;
  complaintName?: string;
  insurance_Contract?: string;
  productName?: string;
  Premium_TotalPremium?: number;
  colUnnamed?: string;
  lastPaymentInstallment?: number;
  contractStatus?: string;
  HeadquartersCode2?: string;
  SubBranchCode2?: string;
  TeamCode2?: string;
  EmployeeCode2?: string;
  EmployeeName2?: string;
  complaintProcessing?: string;
  complaintProcessing_ProcessDate?: string;
  complaintProcessing_InsuranceCompany?: string;
  complaintProcessing_InsuranceCompanyProcessDate?: string;
  colUnnamed2?: string;
  Yn?: string;
  etc?: string;
  FileName?: string;
  colUnnamed3?: string;
}

export interface ImperfectSales {
  Number?: number;
  processDate?: string;
  insuranceCompanyCode?: string;
  policyNumber?: string;
  relatedEmployeeCode?: string;
  Code?: string;
  colUnnamed?: string;
  remarks?: string;
}

export interface ImperfectSalesStats {
  accyymm?: string;
  cdBranch?: string;
  nmBranch?: string;
  lifeQuallity?: number;
  lifeComplain?: number;
  lifeNullity?: number;
  lifeRetract?: number;
  fireQuallity?: number;
  fireCompain?: number;
  fireNullity?: number;
  fireRetract?: number;
}

export interface EducationCourse {
  serialNumber?: number;
  educationCourseName?: string;
  educationType?: string;
  education?: string;
  education2?: string;
  education3?: string;
  colUnnamed?: string;
  colUnnamed2?: string;
  education4?: string;
  education5?: string;
  remarks?: string;
}

export interface EducationCompletion {
  educationCourseSerialNumber?: number;
  serialNumber?: number;
  employeeCode?: string;
  trainingCompletedYn?: string;
  completionFileName?: string;
  completionFilePath?: string;
}

export interface RmsResult {
  accyymm?: string;
  cdBranch?: string;
  t01F01?: number;
  t01F02?: number;
  t01F03?: number;
  t01F04?: number;
  t01F05?: number;
}
