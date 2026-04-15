export interface Transfer {
  seqno?: number;
  accyymm?: string;
  cdDept?: string;
  noEmp?: string;
  nmKorname?: string;
  accountnum?: string;
  bankname?: string;
  depositor?: string;
  transferAmt?: number;
  bonsaholdAmt?: number;
  payAmount?: number;
  senderMemo?: string;
  receiveMemo?: string;
  ynSend?: string;
  etcRemark?: string;
  noRegist?: string;
  dtRegist?: string;
  noModify?: string;
  dtModify?: string;
  // HU_PERSON JOIN fields
  ynRetire?: string;
  cdDept00?: string;
  cdDept05?: string;
  cdDept06?: string;
  cdDept08?: string;
}

export interface TransferAccount {
  noEmp?: string;
  accountnum?: string;
  banknm?: string;
  depositor?: string;
  acctargetyn?: string;
  divtargetyn?: string;
  standardyn?: string;
  noRegist?: string;
  dtRegist?: string;
  noModify?: string;
  dtModify?: string;
}

export interface TransferClose {
  accyymm?: string;
  cdBranch?: string;
  ynClose?: string;
  noRegist?: string;
  dtRegist?: string;
  noModify?: string;
  dtModify?: string;
}

export interface ProfitLoss {
  performanceMonth?: string;
  branchCode?: string;
  subBranchCode?: string;
  colUnnamed?: number;
  subBranchCodePaymentAmount?: number;
  commissionSubBranchCodeDeductionAmount?: number;
  colUnnamed2?: number;
  colUnnamed3?: number;
  fpCommission?: number;
  fpCommission2?: number;
  fpAuto?: number;
  etc1?: number;
  payment?: number;
  subBranchCode1?: number;
  afterTaxPayment?: number;
  etc2?: number;
  colUnnamed4?: number;
  remarks?: string;
  registerEmployeeCode?: string;
  registerDate?: string;
  modifyEmployeeCode?: string;
  modifyDate?: string;
}

export interface ProfitLossCommission {
  performanceMonth?: string;
  branchCode?: string;
  subBranchCode?: string;
  commission?: number;
  branchCodeCommission?: number;
  branchCodeAutoCommission?: number;
  branchCode2?: number;
  subBranchCodeDeductionRate?: number;
  subBranchCodeDeductionAmount?: number;
  subBranchCodeDeductionAmount2?: number;
  subBranchCodeDeduction?: number;
  subBranchCodePaymentAmount?: number;
  etc1?: number;
  col1?: number;
  amount?: number;
  etc2?: number;
  col2?: number;
  paidCommission?: number;
  colUnnamed?: number;
  remarks?: string;
  registerEmployeeCode?: string;
  registerDate?: string;
  modifyEmployeeCode?: string;
  modifyDate?: string;
}

export interface ProfitLossSCh {
  performanceMonth?: string;
  branchCode?: string;
  subBranchCode?: string;
  amount?: number;
  branchCode2?: number;
  branchCode3?: number;
  subBranchCodePaymentRate?: number;
  subBranchCode2?: number;
  colUnnamed?: number;
  fP?: number;
  subBranchCodePayment?: number;
  paymentAmount?: number;
  paymentAmount2?: number;
  remarks?: string;
  registerEmployeeCode?: string;
  registerDate?: string;
  modifyEmployeeCode?: string;
  modifyDate?: string;
}

export interface BranchDeduct {
  accyymm?: string;
  cdDept?: string;
  excelDeptnm?: string;
  deductF01?: number;
  deductF02?: number;
  deductF03?: number;
  deductF04?: number;
  deductF05?: number;
  deductF06?: number;
  deductF07?: number;
  deductF08?: number;
  deductF09?: number;
  deductF10?: number;
  deductF11?: number;
  deductF16?: number;
  deductF17?: number;
  deductF18?: number;
  deductF19?: number;
  deductF20?: number;
  deductF12?: number;
  deductF13?: number;
  deductF14?: number;
  deductF21?: number;
  deductF22?: number;
  deductF23?: number;
  deductF24?: number;
  deductF25?: number;
  deductF15?: number;
  bigoRemark?: string;
  noRegist?: string;
  dtRegist?: string;
  noModify?: string;
  dtModify?: string;
}

export interface YearBizResult {
  accyyyy?: string;
  cdBranch?: string;
  cdRegion?: string;
  cdDivision?: string;
  jcountM01?: number;
  wcountM01?: number;
  ucountM01?: number;
  mnappM01?: number;
  premM01?: number;
  mojiM01?: number;
  yujiM01?: number;
  jcountM02?: number;
  wcountM02?: number;
  ucountM02?: number;
  mnappM02?: number;
  premM02?: number;
  mojiM02?: number;
  yujiM02?: number;
  jcountM03?: number;
  wcountM03?: number;
  ucountM03?: number;
  mnappM03?: number;
  premM03?: number;
  mojiM03?: number;
  yujiM03?: number;
  jcountM04?: number;
  wcountM04?: number;
  ucountM04?: number;
  mnappM04?: number;
  premM04?: number;
  mojiM04?: number;
  yujiM04?: number;
  jcountM05?: number;
  wcountM05?: number;
  ucountM05?: number;
  mnappM05?: number;
  premM05?: number;
  mojiM05?: number;
  yujiM05?: number;
  jcountM06?: number;
  wcountM06?: number;
  ucountM06?: number;
  mnappM06?: number;
  premM06?: number;
  mojiM06?: number;
  yujiM06?: number;
  jcountM07?: number;
  wcountM07?: number;
  ucountM07?: number;
  mnappM07?: number;
  premM07?: number;
  mojiM07?: number;
  yujiM07?: number;
  jcountM08?: number;
  wcountM08?: number;
  ucountM08?: number;
  mnappM08?: number;
  premM08?: number;
  mojiM08?: number;
  yujiM08?: number;
  jcountM09?: number;
  wcountM09?: number;
  ucountM09?: number;
  mnappM09?: number;
  premM09?: number;
  mojiM09?: number;
  yujiM09?: number;
  jcountM10?: number;
  wcountM10?: number;
  ucountM10?: number;
  mnappM10?: number;
  premM10?: number;
  mojiM10?: number;
  yujiM10?: number;
  jcountM11?: number;
  wcountM11?: number;
  ucountM11?: number;
  mnappM11?: number;
  premM11?: number;
  mojiM11?: number;
  yujiM11?: number;
  jcountM12?: number;
  wcountM12?: number;
  ucountM12?: number;
  mnappM12?: number;
  premM12?: number;
  mojiM12?: number;
  yujiM12?: number;
  noRegist?: string;
  dtRegist?: string;
  noModify?: string;
  dtModify?: string;
}

export interface DivisionPremium {
  accyymm?: string;
  cdRegion?: string;
  cdDivision?: string;
  cdBranch?: string;
  cdCompany?: string;
  longshortGb?: string;
  isrcorpcd?: string;
  newrecCnt?: number;
  newrecMnp?: number;
  convertp?: number;
  accpCar?: number;
  life213Gnr?: number;
  gnrrecCnt?: number;
  gnrrecInsurance?: number;
  sAmount?: number;
  mAmount?: number;
  uAmount?: number;
  aAmount?: number;
  cAmount?: number;
  eAmount?: number;
  gnrAmount?: number;
  returnAmt?: number;
  leasereturnAmt?: number;
  dvPromotion1?: number;
  dvPromotion2?: number;
  brPromotion1?: number;
  fpPromotion1?: number;
  premiumTotal?: number;
  deductAmt01?: number;
  deductAmt02?: number;
  deductAmt03?: number;
  deductAmt04?: number;
  deductAmt05?: number;
  deductAmt06?: number;
  deductTax?: number;
  sendAmount?: number;
  noRegist?: string;
  dtRegist?: string;
  noModify?: string;
  dtModify?: string;
}

export interface DivisionDeduct {
  accyymm?: string;
  cdDivision?: string;
  cdCompany?: string;
  longshortGb?: string;
  isrcorpcd?: string;
  deductAmt01?: number;
  deductAmt02?: number;
  deductAmt03?: number;
  deductAmt04?: number;
  deductAmt05?: number;
  deductAmt06?: number;
  deductTax?: number;
  sendAmount?: number;
  noRegist?: string;
  dtRegist?: string;
  noModify?: string;
  dtModify?: string;
}

export interface SeizureManagement {
  baseMonth?: string;
  employeeCode?: string;
  caseNumber?: string;
  seizureSerialNumber?: number;
  receptionDate?: string;
  claimAmount?: number;
  seizureStatus?: string;
  seizureType?: string;
  monthlyFixedTargetAmount?: number;
  currentMonthDeductPayment?: number;
  seizureCumulative?: number;
  seizureBalance?: number;
  releaseDate?: string;
  paymentDate2?: string;
  paymentAmount2?: number;
  registerEmployeeCode?: string;
  registerDate?: string;
  modifyEmployeeCode?: string;
  modifyDate?: string;
  employeeName?: string;
}

export interface CashStatement {
  serialNumber?: number;
  colUnnamed?: string;
  storeCode?: string;
  code?: string;
  colUnnamed2?: string;
  transaction?: string;
  amount?: number;
  amount2?: number;
  colUnnamed3?: number;
  colUnnamed4?: string;
  accountNumber?: string;
  bank?: string;
  transactionCategory?: string;
  content?: string;
  colUnnamed5?: string;
  transactionName?: string;
}

export interface CashStatementEtc {
  serialNumber?: number;
  colUnnamed?: string;
  storeCode?: string;
  dateValue?: string;
  colUnnamed2?: string;
  transactionName?: string;
  amount?: number;
  colUnnamed3?: string;
  number?: string;
}

export interface CashStatementDGSOO {
  performanceMonth?: string;
  storeCode?: string;
  colUnnamed?: number;
  colUnnamed2?: number;
  colUnnamed3?: number;
  business?: number;
  businessRate?: number;
  colUnnamed4?: number;
  rate?: number;
  salesManagement?: number;
  salesManagementRate?: number;
  profitLoss2?: number;
  colUnnamed5?: number;
}

export interface DeclarationGSS {
  serialNumber?: number;
  colUnnamed?: string;
  storeCode?: string;
  writeDate?: string;
  number?: string;
  issueDateValue?: string;
  dateValue?: string;
  businessRegistrationNumber?: string;
  supplierName?: string;
  supplierRepresentative?: string;
  buyerBusinessRegistrationNumber?: string;
  buyerName?: string;
  buyerRepresentative?: string;
  totalAmount?: number;
  supplyPrice?: number;
  issueType?: string;
  remarks?: string;
  category?: string;
  itemName?: string;
  itemQuantity?: number;
  itemSupplyPrice?: number;
  itemRemarks?: string;
}

export interface DeclarationTaxGSS {
  serialNumber?: number;
  colUnnamed?: string;
  storeCode?: string;
  category?: string;
  writeDate?: string;
  number?: string;
  issueDateValue?: string;
  dateValue?: string;
  businessRegistrationNumber?: string;
  supplierName?: string;
  supplierRepresentative?: string;
  buyerBusinessRegistrationNumber?: string;
  buyerName?: string;
  buyerRepresentative?: string;
  totalAmount?: number;
  supplyPrice?: number;
  taxAmount?: number;
  issueType?: string;
  remarks?: string;
  category2?: string;
  itemName?: string;
  itemQuantity?: number;
  itemSupplyPrice?: number;
  itemTaxAmount?: number;
  itemRemarks?: string;
}
