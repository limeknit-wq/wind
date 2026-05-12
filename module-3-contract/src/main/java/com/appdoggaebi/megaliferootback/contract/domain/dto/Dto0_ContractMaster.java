package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import lombok.Data;

@Data
public class Dto0_ContractMaster {

    private String insuranceCompanyCode;              // ← ContractMaster.insuranceCompanyCode (계약마스터.보험사코드) | GA: partnerCompany (계약마스터_GA.제휴사)
    private String policyNumber;                      // ← ContractMaster.policyNumber (계약마스터.증권번호) | GA: policyNumber (계약마스터_GA.증권번호)
    private Integer contractCode;                     // ← GA: ContractMasterGa.contractCode (계약마스터_GA.계약코드) — ContractMaster에는 없음
    private String groupPolicyNumber;                 // ← ContractMaster.groupPolicyNumber (계약마스터.단체증권번호)
    private String vehicleNumber;                     // ← ContractMaster.vehicleNumber (계약마스터.차량번호) | GA: vehicleNumber (계약마스터_GA.차량번호)
    private String contractDate;                      // ← ContractMaster.contractDate (계약마스터.계약일자) | GA: contractDate (계약마스터_GA.계약일자)
    private String modifiedContractDate;              // ← ContractMaster.modifiedContractDate (계약마스터.수정계약일자)
    private String insuranceStartDate;                // ← ContractMaster.insuranceStartDate (계약마스터.보험개시일자) | GA: DateValue (계약마스터_GA.개시일자)
    private String insuranceEndDate;                  // ← ContractMaster.insuranceEndDate (계약마스터.보험종기일자)
    private String contractType;                      // ← ContractMaster.contractType (계약마스터.계약구분) | GA: contractType (계약마스터_GA.계약구분)
    private String insuranceTypeCode;                 // ← ContractMaster.insuranceTypeCode (계약마스터.보종코드) | GA: insuranceTypeCode (계약마스터_GA.보종코드)
    private String insuranceTypeDetail;               // ← ContractMaster.insuranceTypeDetail (계약마스터.보종상세) | GA: insuranceTypeDetail (계약마스터_GA.보종상세)
    private String productGroup;                      // ← ContractMaster.productGroup (계약마스터.상품군) | GA: productCategory (계약마스터_GA.상품종류)
    private String insuranceProductCode;              // ← ContractMaster.insuranceProductCode (계약마스터.보험사상품코드) | GA: insuranceProductCode (계약마스터_GA.보험사상품코드)
    private String productCode;                       // ← ContractMaster.productCode (계약마스터.상품코드) | GA: productCode (계약마스터_GA.상품코드)
    private String productName;                       // ← ContractMaster.productName (계약마스터.상품명) | GA: productName (계약마스터_GA.상품명)
    private String paymentCycle;                      // ← ContractMaster.paymentCycle (계약마스터.납입주기) | GA: paymentMethod (계약마스터_GA.납입방법)
    private String collectionMethod;                  // ← ContractMaster.collectionMethod (계약마스터.수금방법) | GA: collectionMethod (계약마스터_GA.수금방법)
    private String paymentDueCode;                    // ← ContractMaster.paymentDueCode (계약마스터.납기코드)
    private String paymentPeriodType;                 // ← ContractMaster.paymentPeriodType (계약마스터.납입기간종류) | GA: paymentCategory (계약마스터_GA.납입구분)
    private String paymentDueName;                    // ← ContractMaster.paymentDueName (계약마스터.납기명)
    private String insurancePeriod;                   // ← ContractMaster.insurancePeriod (계약마스터.보험기간) | GA: insurance (계약마스터_GA.보험만기)
    private String insurancePeriodType;               // ← ContractMaster.insurancePeriodType (계약마스터.보험기간종류) | GA: insuranceCategory (계약마스터_GA.보험만기구분)
    private Integer pensionStartAge;                  // ← ContractMaster.pensionStartAge (계약마스터.연금개시연령)
    private String maturityDate;                      // ← ContractMaster.maturityDate (계약마스터.만기일자) | GA: maturityDate (계약마스터_GA.만기일자)
    private String maturityDate2;                     // ← ContractMaster.maturityDate2 (계약마스터.만기일자2)
    private String expiryDate;                        // ← ContractMaster.expiryDate (계약마스터.소멸일자)
    private Integer upcomingInstallment;              // ← ContractMaster.upcomingInstallment (계약마스터.도래회차)
    private Long lastPaymentInstallment;              // ← ContractMaster.lastPaymentInstallment (계약마스터.최종납입회차) | GA: paymentInstallment→Long (계약마스터_GA.납입회차)
    private String lastPaymentDate;                   // ← ContractMaster.lastPaymentDate (계약마스터.최종납입일) | GA: lastPayDate (계약마스터_GA.최종납입일자)
    private String lastPaymentMonth;                  // ← ContractMaster.lastPaymentMonth (계약마스터.최종납입월도) | GA: lastPaymentMonth (계약마스터_GA.최종납입월도)
    private String Status;                            // ← ContractMaster.Status (계약마스터.수금상태)
    private String contractStatus;                    // ← ContractMaster.contractStatus (계약마스터.계약상태) | GA: contractStatus (계약마스터_GA.계약상태)
    private String contractStatusInsurer;             // ← ContractMaster.contractStatusInsurer (계약마스터.계약상태_원수사)
    private String contractStatusBranch;              // ← ContractMaster.contractStatusBranch (계약마스터.계약상태_지사)
    private String contractDetailStatus;              // ← ContractMaster.contractDetailStatus (계약마스터.계약상세상태) | GA: contractDetailStatus (계약마스터_GA.계약상세상태)
    private String returnReason;                      // ← ContractMaster.returnReason (계약마스터.반송사유)
    private Long insuranceAmount;                     // ← ContractMaster.insuranceAmount (계약마스터.보험가입금액)
    private Long firstPremium;                        // ← ContractMaster.firstPremium (계약마스터.초회보험료)
    private Long originalPremium;                     // ← ContractMaster.originalPremium (계약마스터.원보험료) | GA: paidPremium→Long (계약마스터_GA.납입보험료)
    private Long actualPremium;                       // ← ContractMaster.actualPremium (계약마스터.실보험료) | GA: Amount (계약마스터_GA.실납입금액)
    private Long monthlyPremium;                      // ← ContractMaster.monthlyPremium (계약마스터.월납P)
    private Long monthlyConvertedPremium;             // ← ContractMaster.monthlyConvertedPremium (계약마스터.월납환산P)
    private Long insurerConvertedP1stYear;            // ← ContractMaster.insurerConvertedP1stYear (계약마스터.보험사환산P_1차년도)
    private Long insurerConvertedP2ndYear;            // ← ContractMaster.insurerConvertedP2ndYear (계약마스터.보험사환산P_2차년도)
    private Long insurerConvertedP3rdYear;            // ← ContractMaster.insurerConvertedP3rdYear (계약마스터.보험사환산P_3차년도)
    private Long convertedP1stYear;                   // ← ContractMaster.convertedP1stYear (계약마스터.환산P_1차년도) | GA: convertedPremium→Long (계약마스터_GA.환산보험료)
    private Long convertedP2ndYear;                   // ← ContractMaster.convertedP2ndYear (계약마스터.환산P_2차년도) | GA: convertedPremium2→Long (계약마스터_GA.환산보험료2차)
    private Long convertedP3rdYear;                   // ← ContractMaster.convertedP3rdYear (계약마스터.환산P_3차년도) | GA: convertedPremium3→Long (계약마스터_GA.환산보험료3차)
    private Long mc1stYear;                           // ← ContractMaster.mc1stYear (계약마스터.MC_1차년도)
    private Long mc2ndYear;                           // ← ContractMaster.mc2ndYear (계약마스터.MC_2차년도)
    private Long mc3rdYear;                           // ← ContractMaster.mc3rdYear (계약마스터.MC_3차년도)
    private Long totalConvertedPremium;               // ← ContractMaster.totalConvertedPremium (계약마스터.총환산P)
    private String recruitAgentCode;                  // ← ContractMaster.recruitAgentCode (계약마스터.모집사용인코드)
    private String recruitEmployeeCode;               // ← ContractMaster.recruitEmployeeCode (계약마스터.모집사원코드) | GA: recruitEmployeeCode (계약마스터_GA.모집사원코드)
    private String managerAgentCode;                  // ← ContractMaster.managerAgentCode (계약마스터.관리인사용인코드)
    private String managerEmployeeCode;               // ← ContractMaster.managerEmployeeCode (계약마스터.관리사원코드)
    private String collectionAgentCode;               // ← ContractMaster.collectionAgentCode (계약마스터.수금사용인코드)
    private String collectionEmployeeCode;            // ← ContractMaster.collectionEmployeeCode (계약마스터.수금사원코드) | GA: collectionEmployeeCode (계약마스터_GA.수금사원코드)
    private Long contractorCustomerNumber;            // ← ContractMaster.contractorCustomerNumber (계약마스터.계약자고객번호)
    private String contractorType;                    // ← ContractMaster.contractorType (계약마스터.계약자구분) | GA: contractorType (계약마스터_GA.계약자구분)
    private String contractorName;                    // ← ContractMaster.contractorName (계약마스터.계약자명) | GA: contractor (계약마스터_GA.계약자)
    private String contractorCeoName;                 // ← ContractMaster.contractorCeoName (계약마스터.계약자CEO명)
    private String contractorResidentNumber;          // ← ContractMaster.contractorResidentNumber (계약마스터.계약자주민번호) | GA: contractorResidentNumber (계약마스터_GA.계약자주민번호)
    private String contractorForeignerType;           // ← ContractMaster.contractorForeignerType (계약마스터.계약자외국인구분)
    private String contractorPhone;                   // ← ContractMaster.contractorPhone (계약마스터.계약자전화번호) | GA: contractorPhone (계약마스터_GA.계약자전화번호)
    private String contractorPhone2;                  // ← ContractMaster.contractorPhone2 (계약마스터.계약자전화번호2)
    private String contractorPhone3;                  // ← ContractMaster.contractorPhone3 (계약마스터.계약자전화번호3)
    private String contractorMobile;                  // ← ContractMaster.contractorMobile (계약마스터.계약자휴대폰번호) | GA: contractorMobile (계약마스터_GA.계약자휴대폰)
    private String contractorMobile2;                 // ← ContractMaster.contractorMobile2 (계약마스터.계약자휴대폰번호2)
    private String contractorMobile3;                 // ← ContractMaster.contractorMobile3 (계약마스터.계약자휴대폰번호3)
    private String contractorEmail;                   // ← ContractMaster.contractorEmail (계약마스터.계약자이메일) | GA: contractorEmail (계약마스터_GA.계약자이메일)
    private String contractorZipCode;                 // ← ContractMaster.contractorZipCode (계약마스터.계약자우편번호) | GA: contractorZipCode (계약마스터_GA.계약자우편번호)
    private String contractorAddress1;                // ← ContractMaster.contractorAddress1 (계약마스터.계약자주소1) | GA: contractor2 (계약마스터_GA.계약자집주소)
    private String contractorAddress2;                // ← ContractMaster.contractorAddress2 (계약마스터.계약자주소2) | GA: contractorDetail (계약마스터_GA.계약자집상세주소)
    private String contractorJob;                     // ← ContractMaster.contractorJob (계약마스터.계약자직업)
    private Long insuredCustomerNumber;               // ← ContractMaster.insuredCustomerNumber (계약마스터.주피보험자고객번호)
    private String insuredType;                       // ← ContractMaster.insuredType (계약마스터.주피보험자구분) | GA: insuredCategory (계약마스터_GA.피보험자구분)
    private String insuredName;                       // ← ContractMaster.insuredName (계약마스터.주피보험자명) | GA: insured (계약마스터_GA.피보험자)
    private String insuredCeoName;                    // ← ContractMaster.insuredCeoName (계약마스터.주피보험자CEO명)
    private String insuredResidentNumber;             // ← ContractMaster.insuredResidentNumber (계약마스터.주피보험자주민번호) | GA: insuredResidentNumber (계약마스터_GA.피보험자주민번호)
    private String insuredForeignerType;              // ← ContractMaster.insuredForeignerType (계약마스터.주피보험자외국인구분)
    private String insuredPhone;                      // ← ContractMaster.insuredPhone (계약마스터.주피보험자전화번호) | GA: insuredPhoneNumber (계약마스터_GA.피보험자전화번호)
    private String insuredPhone2;                     // ← ContractMaster.insuredPhone2 (계약마스터.주피보험자전화번호2)
    private String insuredPhone3;                     // ← ContractMaster.insuredPhone3 (계약마스터.주피보험자전화번호3)
    private String insuredMobile;                     // ← ContractMaster.insuredMobile (계약마스터.주피보험자휴대폰번호) | GA: insuredMobile (계약마스터_GA.피보험자휴대폰)
    private String insuredMobile2;                    // ← ContractMaster.insuredMobile2 (계약마스터.주피보험자휴대폰번호2)
    private String insuredMobile3;                    // ← ContractMaster.insuredMobile3 (계약마스터.주피보험자휴대폰번호3)
    private String insuredEmail;                      // ← ContractMaster.insuredEmail (계약마스터.주피보험자이메일) | GA: insuredEmail (계약마스터_GA.피보험자이메일)
    private String insuredZipCode;                    // ← ContractMaster.insuredZipCode (계약마스터.주피보험자우편번호) | GA: insuredZipCode (계약마스터_GA.피보험자우편번호)
    private String insuredAddress;                    // ← ContractMaster.insuredAddress (계약마스터.주피보험자주소) | GA: insured2 (계약마스터_GA.피보험자집주소)
    private String insuredDetailAddress;              // ← ContractMaster.insuredDetailAddress (계약마스터.주피보험자상세주소) | GA: insuredDetail (계약마스터_GA.피보험자집상세주소)
    private String insuredJob;                        // ← ContractMaster.insuredJob (계약마스터.주피보험자직업)
    private String contractorRelation;                // ← ContractMaster.contractorRelation (계약마스터.계약자와관계)
    private String desiredTransferDate;               // ← ContractMaster.desiredTransferDate (계약마스터.이체희망일자)
    private String transferDate;                      // ← ContractMaster.transferDate (계약마스터.이체일자) | GA: transferDate (계약마스터_GA.이체일자)
    private String bankName;                          // ← ContractMaster.bankName (계약마스터.은행명)
    private String accountNumber;                     // ← ContractMaster.accountNumber (계약마스터.계좌번호)
    private String accountHolder;                     // ← ContractMaster.accountHolder (계약마스터.예금주)
    private String accountHolderResidentNumber;       // ← ContractMaster.accountHolderResidentNumber (계약마스터.예금주주민번호)
    private String virtualAccount;                    // ← ContractMaster.virtualAccount (계약마스터.가상계좌)
    private String contractTransferType;              // ← ContractMaster.contractTransferType (계약마스터.계약이관구분)
    private String endorsementType;                   // ← ContractMaster.endorsementType (계약마스터.배서구분)
    private String receiptStatus;                     // ← ContractMaster.receiptStatus (계약마스터.접수상태)
    private Double adjustmentRate;                    // ← ContractMaster.adjustmentRate (계약마스터.조정율)
    private Double productConversionRate;             // ← ContractMaster.productConversionRate (계약마스터.상품별환산율)
    private String nextMonthCommissionApplyYn;        // ← ContractMaster.nextMonthCommissionApplyYn (계약마스터.익월수수료적용여부)
    private String prepaymentYn;                      // ← ContractMaster.prepaymentYn (계약마스터.선납여부)
    private Integer prepaymentMonths;                 // ← ContractMaster.prepaymentMonths (계약마스터.선납개월수)
    private String contractConcept;                   // ← ContractMaster.contractConcept (계약마스터.계약컨셉)
    private Integer closingId;                        // ← ContractMaster.closingId (계약마스터.마감아이디)
    private Integer selfContractInfo;                 // ← ContractMaster.selfContractInfo (계약마스터.본인계약정보)
    private Integer highValueContractYn;              // ← ContractMaster.highValueContractYn (계약마스터.고액계약여부)
    private String renewalYn;                         // ← ContractMaster.renewalYn (계약마스터.갱신여부)
    private String mobileContractYn;                  // ← ContractMaster.mobileContractYn (계약마스터.모바일계약여부)
    private Long privacyConsentId;                    // ← ContractMaster.privacyConsentId (계약마스터.개인정보동의ID)
    private String remarks;                           // ← ContractMaster.remarks (계약마스터.비고) | GA: remarks (계약마스터_GA.비고)
    private Integer contractId;                       // ← ContractMaster.contractId (계약마스터.계약아이디)
    private String insurerCollectionAgentCode;        // ← ContractMaster.insurerCollectionAgentCode (계약마스터.원수사수금사용인코드)
    private String insurerCollectionEmployeeCode;     // ← ContractMaster.insurerCollectionEmployeeCode (계약마스터.원수사수금사원코드)
    private String statusChangeDate;                  // ← ContractMaster.statusChangeDate (계약마스터.상태변경일자) | GA: statusChangeDate (계약마스터_GA.상태변경일자)
    private String transferOutDate;                   // ← ContractMaster.transferOutDate (계약마스터.전출일)
    private String transferInDate;                    // ← ContractMaster.transferInDate (계약마스터.전입일)

    // 조인 enrichment 필드 (서비스에서 설정)
    private String recruitEmployeeName;               // ← [enrichment] Employee/SyClosingEmployeeMaster.employeeName lookup by recruitEmployeeCode
    private String collectionEmployeeName;            // ← [enrichment] Employee/SyClosingEmployeeMaster.employeeName lookup by collectionEmployeeCode
    private String insuranceCompanyName;              // ← [enrichment] 보험사명 캐시 lookup by insuranceCompanyCode
    // 조직계층 enrichment (마감 사원마스터 기준)
    private String businessUnitName;                  // ← [enrichment] 마감사원마스터 조직계층 사업단명
    private String headquartersName;                  // ← [enrichment] 마감사원마스터 조직계층 본부명
    private String subBranchName;                     // ← [enrichment] 마감사원마스터 조직계층 지점명
    private String centerName;                        // ← [enrichment] 마감사원마스터 조직계층 센터명
    private String teamName;                          // ← [enrichment] 마감사원마스터 조직계층 팀명

    public Dto0_ContractMaster(ContractMaster entity) {
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.groupPolicyNumber = entity.getGroupPolicyNumber();
        this.vehicleNumber = entity.getVehicleNumber();
        this.contractDate = entity.getContractDate();
        this.modifiedContractDate = entity.getModifiedContractDate();
        this.insuranceStartDate = entity.getInsuranceStartDate();
        this.insuranceEndDate = entity.getInsuranceEndDate();
        this.contractType = entity.getContractType();
        this.insuranceTypeCode = entity.getInsuranceTypeCode();
        this.insuranceTypeDetail = entity.getInsuranceTypeDetail();
        this.productGroup = entity.getProductGroup();
        this.insuranceProductCode = entity.getInsuranceProductCode();
        this.productCode = entity.getProductCode();
        this.productName = entity.getProductName();
        this.paymentCycle = entity.getPaymentCycle();
        this.collectionMethod = entity.getCollectionMethod();
        this.paymentDueCode = entity.getPaymentDueCode();
        this.paymentPeriodType = entity.getPaymentPeriodType();
        this.paymentDueName = entity.getPaymentDueName();
        this.insurancePeriod = entity.getInsurancePeriod();
        this.insurancePeriodType = entity.getInsurancePeriodType();
        this.pensionStartAge = entity.getPensionStartAge();
        this.maturityDate = entity.getMaturityDate();
        this.maturityDate2 = entity.getMaturityDate2();
        this.expiryDate = entity.getExpiryDate();
        this.upcomingInstallment = entity.getUpcomingInstallment();
        this.lastPaymentInstallment = entity.getLastPaymentInstallment();
        this.lastPaymentDate = entity.getLastPaymentDate();
        this.lastPaymentMonth = entity.getLastPaymentMonth();
        this.Status = entity.getStatus();
        this.contractStatus = entity.getContractStatus();
        this.contractStatusInsurer = entity.getContractStatusInsurer();
        this.contractStatusBranch = entity.getContractStatusBranch();
        this.contractDetailStatus = entity.getContractDetailStatus();
        this.returnReason = entity.getReturnReason();
        this.insuranceAmount = entity.getInsuranceAmount();
        this.firstPremium = entity.getFirstPremium();
        this.originalPremium = entity.getOriginalPremium();
        this.actualPremium = entity.getActualPremium();
        this.monthlyPremium = entity.getMonthlyPremium();
        this.monthlyConvertedPremium = entity.getMonthlyConvertedPremium();
        this.insurerConvertedP1stYear = entity.getInsurerConvertedP1stYear();
        this.insurerConvertedP2ndYear = entity.getInsurerConvertedP2ndYear();
        this.insurerConvertedP3rdYear = entity.getInsurerConvertedP3rdYear();
        this.convertedP1stYear = entity.getConvertedP1stYear();
        this.convertedP2ndYear = entity.getConvertedP2ndYear();
        this.convertedP3rdYear = entity.getConvertedP3rdYear();
        this.mc1stYear = entity.getMc1stYear();
        this.mc2ndYear = entity.getMc2ndYear();
        this.mc3rdYear = entity.getMc3rdYear();
        this.totalConvertedPremium = entity.getTotalConvertedPremium();
        this.recruitAgentCode = entity.getRecruitAgentCode();
        this.recruitEmployeeCode = entity.getRecruitEmployeeCode();
        this.managerAgentCode = entity.getManagerAgentCode();
        this.managerEmployeeCode = entity.getManagerEmployeeCode();
        this.collectionAgentCode = entity.getCollectionAgentCode();
        this.collectionEmployeeCode = entity.getCollectionEmployeeCode();
        this.contractorCustomerNumber = entity.getContractorCustomerNumber();
        this.contractorType = entity.getContractorType();
        this.contractorName = entity.getContractorName();
        this.contractorCeoName = entity.getContractorCeoName();
        this.contractorResidentNumber = entity.getContractorResidentNumber();
        this.contractorForeignerType = entity.getContractorForeignerType();
        this.contractorPhone = entity.getContractorPhone();
        this.contractorPhone2 = entity.getContractorPhone2();
        this.contractorPhone3 = entity.getContractorPhone3();
        this.contractorMobile = entity.getContractorMobile();
        this.contractorMobile2 = entity.getContractorMobile2();
        this.contractorMobile3 = entity.getContractorMobile3();
        this.contractorEmail = entity.getContractorEmail();
        this.contractorZipCode = entity.getContractorZipCode();
        this.contractorAddress1 = entity.getContractorAddress1();
        this.contractorAddress2 = entity.getContractorAddress2();
        this.contractorJob = entity.getContractorJob();
        this.insuredCustomerNumber = entity.getInsuredCustomerNumber();
        this.insuredType = entity.getInsuredType();
        this.insuredName = entity.getInsuredName();
        this.insuredCeoName = entity.getInsuredCeoName();
        this.insuredResidentNumber = entity.getInsuredResidentNumber();
        this.insuredForeignerType = entity.getInsuredForeignerType();
        this.insuredPhone = entity.getInsuredPhone();
        this.insuredPhone2 = entity.getInsuredPhone2();
        this.insuredPhone3 = entity.getInsuredPhone3();
        this.insuredMobile = entity.getInsuredMobile();
        this.insuredMobile2 = entity.getInsuredMobile2();
        this.insuredMobile3 = entity.getInsuredMobile3();
        this.insuredEmail = entity.getInsuredEmail();
        this.insuredZipCode = entity.getInsuredZipCode();
        this.insuredAddress = entity.getInsuredAddress();
        this.insuredDetailAddress = entity.getInsuredDetailAddress();
        this.insuredJob = entity.getInsuredJob();
        this.contractorRelation = entity.getContractorRelation();
        this.desiredTransferDate = entity.getDesiredTransferDate();
        this.transferDate = entity.getTransferDate();
        this.bankName = entity.getBankName();
        this.accountNumber = entity.getAccountNumber();
        this.accountHolder = entity.getAccountHolder();
        this.accountHolderResidentNumber = entity.getAccountHolderResidentNumber();
        this.virtualAccount = entity.getVirtualAccount();
        this.contractTransferType = entity.getContractTransferType();
        this.endorsementType = entity.getEndorsementType();
        this.receiptStatus = entity.getReceiptStatus();
        this.adjustmentRate = entity.getAdjustmentRate();
        this.productConversionRate = entity.getProductConversionRate();
        this.nextMonthCommissionApplyYn = entity.getNextMonthCommissionApplyYn();
        this.prepaymentYn = entity.getPrepaymentYn();
        this.prepaymentMonths = entity.getPrepaymentMonths();
        this.contractConcept = entity.getContractConcept();
        this.closingId = entity.getClosingId();
        this.selfContractInfo = entity.getSelfContractInfo();
        this.highValueContractYn = entity.getHighValueContractYn();
        this.renewalYn = entity.getRenewalYn();
        this.mobileContractYn = entity.getMobileContractYn();
        this.privacyConsentId = entity.getPrivacyConsentId();
        this.remarks = entity.getRemarks();
        this.contractId = entity.getContractId();
        this.insurerCollectionAgentCode = entity.getInsurerCollectionAgentCode();
        this.insurerCollectionEmployeeCode = entity.getInsurerCollectionEmployeeCode();
        this.statusChangeDate = entity.getStatusChangeDate();
        this.transferOutDate = entity.getTransferOutDate();
        this.transferInDate = entity.getTransferInDate();
    }

    /**
     * ContractMasterGa(계약마스터_GA)로부터 Dto0_ContractMaster 생성 — UNION 조회용
     */
    public Dto0_ContractMaster(ContractMasterGa ga) {
        this.insuranceCompanyCode = ga.getPartnerCompany();
        this.policyNumber = ga.getPolicyNumber();
        this.contractCode = ga.getContractCode();
        this.vehicleNumber = ga.getVehicleNumber();
        this.contractDate = ga.getContractDate();
        this.insuranceStartDate = ga.getDateValue();
        this.contractType = ga.getContractType();
        this.insuranceTypeCode = ga.getInsuranceTypeCode();
        this.insuranceTypeDetail = ga.getInsuranceTypeDetail();
        this.productGroup = ga.getProductCategory();
        this.insuranceProductCode = ga.getInsuranceProductCode();
        this.productCode = ga.getProductCode();
        this.productName = ga.getProductName();
        this.paymentCycle = ga.getPaymentMethod();
        this.collectionMethod = ga.getCollectionMethod();
        this.paymentPeriodType = ga.getPaymentCategory();
        this.insurancePeriod = ga.getInsurance();
        this.insurancePeriodType = ga.getInsuranceCategory();
        this.maturityDate = ga.getMaturityDate();
        this.lastPaymentInstallment = ga.getPaymentInstallment() != null ? ga.getPaymentInstallment().longValue() : null;
        this.lastPaymentDate = ga.getLastPayDate();
        this.lastPaymentMonth = ga.getLastPaymentMonth();
        this.contractStatus = ga.getContractStatus();
        this.contractDetailStatus = ga.getContractDetailStatus();
        this.originalPremium = ga.getPaidPremium() != null ? ga.getPaidPremium().longValue() : null;
        this.actualPremium = ga.getAmount();
        this.convertedP1stYear = ga.getConvertedPremium() != null ? ga.getConvertedPremium().longValue() : null;
        this.convertedP2ndYear = ga.getConvertedPremium2() != null ? ga.getConvertedPremium2().longValue() : null;
        this.convertedP3rdYear = ga.getConvertedPremium3() != null ? ga.getConvertedPremium3().longValue() : null;
        this.recruitEmployeeCode = ga.getRecruitEmployeeCode();
        this.collectionEmployeeCode = ga.getCollectionEmployeeCode();
        this.contractorType = ga.getContractorType();
        this.contractorName = ga.getContractor();
        this.contractorResidentNumber = ga.getContractorResidentNumber();
        this.contractorPhone = ga.getContractorPhone();
        this.contractorMobile = ga.getContractorMobile();
        this.contractorEmail = ga.getContractorEmail();
        this.contractorZipCode = ga.getContractorZipCode();
        this.contractorAddress1 = ga.getContractor2();
        this.contractorAddress2 = ga.getContractorDetail();
        this.insuredType = ga.getInsuredCategory();
        this.insuredName = ga.getInsured();
        this.insuredResidentNumber = ga.getInsuredResidentNumber();
        this.insuredPhone = ga.getInsuredPhoneNumber();
        this.insuredMobile = ga.getInsuredMobile();
        this.insuredEmail = ga.getInsuredEmail();
        this.insuredZipCode = ga.getInsuredZipCode();
        this.insuredAddress = ga.getInsured2();
        this.insuredDetailAddress = ga.getInsuredDetail();
        this.transferDate = ga.getTransferDate();
        this.statusChangeDate = ga.getStatusChangeDate();
        this.remarks = ga.getRemarks();
    }
}
