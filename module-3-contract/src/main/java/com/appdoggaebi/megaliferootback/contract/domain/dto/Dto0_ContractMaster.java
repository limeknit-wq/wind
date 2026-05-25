package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa2V;
import com.appdoggaebi.megaliferootback.contract.domain.entity.NewContractMaster;
import lombok.Data;

@Data
public class Dto0_ContractMaster {

    private String insuranceCompanyCode;              // ContractMaster.insuranceCompanyCode | GA: partnerCompany
    private String policyNumber;                      // ContractMaster.policyNumber | GA: policyNumber
    private Integer contractCode;                     // GA: ContractMasterGa.contractCode — ContractMaster에는 없음
    private String groupPolicyNumber;                 // ContractMaster.groupPolicyNumber
    private String vehicleNumber;                     // ContractMaster.vehicleNumber | GA: vehicleNumber
    private String contractDate;                      // ContractMaster.contractDate | GA: contractDate
    private String modifiedContractDate;              // ContractMaster.modifiedContractDate
    private String insuranceStartDate;                // ContractMaster.insuranceStartDate | GA: DateValue
    private String insuranceEndDate;                  // ContractMaster.insuranceEndDate
    private String contractType;                      // ContractMaster.contractType | GA: contractType
    private String insuranceTypeCode;                 // ContractMaster.insuranceTypeCode | GA: insuranceTypeCode
    private String insuranceTypeDetail;               // ContractMaster.insuranceTypeDetail | GA: insuranceTypeDetail
    private String productGroup;                      // ContractMaster.productGroup | GA: productCategory
    private String insuranceProductCode;              // ContractMaster.insuranceProductCode | GA: insuranceProductCode
    private String productCode;                       // ContractMaster.productCode | GA: productCode
    private String productName;                       // ContractMaster.productName | GA: productName
    private String paymentCycle;                      // ContractMaster.paymentCycle | GA: paymentMethod
    private String collectionMethod;                  // ContractMaster.collectionMethod | GA: collectionMethod
    private String paymentDueCode;                    // ContractMaster.paymentDueCode
    private String paymentPeriodType;                 // ContractMaster.paymentPeriodType | GA: paymentCategory
    private String paymentDueName;                    // ContractMaster.paymentDueName
    private String insurancePeriod;                   // ContractMaster.insurancePeriod | GA: insurance
    private String insurancePeriodType;               // ContractMaster.insurancePeriodType | GA: insuranceCategory
    private Integer pensionStartAge;                  // ContractMaster.pensionStartAge
    private String maturityDate;                      // ContractMaster.maturityDate | GA: maturityDate
    private String maturityDate2;                     // ContractMaster.maturityDate2
    private String expiryDate;                        // ContractMaster.expiryDate
    private Integer upcomingInstallment;              // ContractMaster.upcomingInstallment
    private Long lastPaymentInstallment;              // ContractMaster.lastPaymentInstallment | GA: paymentInstallment→Long
    private String lastPaymentDate;                   // ContractMaster.lastPaymentDate | GA: lastPayDate
    private String lastPaymentMonth;                  // ContractMaster.lastPaymentMonth | GA: lastPaymentMonth
    private String Status;                            // ContractMaster.Status
    private String contractStatus;                    // ContractMaster.contractStatus | GA: contractStatus
    private String contractStatusInsurer;             // ContractMaster.contractStatusInsurer
    private String contractStatusBranch;              // ContractMaster.contractStatusBranch
    private String contractDetailStatus;              // ContractMaster.contractDetailStatus | GA: contractDetailStatus
    private String returnReason;                      // ContractMaster.returnReason
    private Long insuranceAmount;                     // ContractMaster.insuranceAmount
    private Long firstPremium;                        // ContractMaster.firstPremium
    private Long originalPremium;                     // ContractMaster.originalPremium | GA: paidPremium→Long
    private Long actualPremium;                       // ContractMaster.actualPremium | GA: Amount
    private Long monthlyPremium;                      // ContractMaster.monthlyPremium
    private Long monthlyConvertedPremium;             // ContractMaster.monthlyConvertedPremium
    private Long insurerConvertedP1stYear;            // ContractMaster.insurerConvertedP1stYear
    private Long insurerConvertedP2ndYear;            // ContractMaster.insurerConvertedP2ndYear
    private Long insurerConvertedP3rdYear;            // ContractMaster.insurerConvertedP3rdYear
    private Long convertedP1stYear;                   // ContractMaster.convertedP1stYear | GA: convertedPremium→Long
    private Long convertedP2ndYear;                   // ContractMaster.convertedP2ndYear | GA: convertedPremium2→Long
    private Long convertedP3rdYear;                   // ContractMaster.convertedP3rdYear | GA: convertedPremium3→Long
    private Long mc1stYear;                           // ContractMaster.mc1stYear
    private Long mc2ndYear;                           // ContractMaster.mc2ndYear
    private Long mc3rdYear;                           // ContractMaster.mc3rdYear
    private Long totalConvertedPremium;               // ContractMaster.totalConvertedPremium
    private String recruitAgentCode;                  // ContractMaster.recruitAgentCode
    private String recruitEmployeeCode;               // ContractMaster.recruitEmployeeCode | GA: recruitEmployeeCode
    private String managerAgentCode;                  // ContractMaster.managerAgentCode
    private String managerEmployeeCode;               // ContractMaster.managerEmployeeCode
    private String collectionAgentCode;               // ContractMaster.collectionAgentCode
    private String collectionEmployeeCode;            // ContractMaster.collectionEmployeeCode | GA: collectionEmployeeCode
    private Long contractorCustomerNumber;            // ContractMaster.contractorCustomerNumber
    private String contractorType;                    // ContractMaster.contractorType | GA: contractorType
    private String contractorName;                    // ContractMaster.contractorName | GA: contractor
    private String contractorCeoName;                 // ContractMaster.contractorCeoName
    private String contractorResidentNumber;          // ContractMaster.contractorResidentNumber | GA: contractorResidentNumber
    private String contractorForeignerType;           // ContractMaster.contractorForeignerType
    private String contractorPhone;                   // ContractMaster.contractorPhone | GA: contractorPhone
    private String contractorPhone2;                  // ContractMaster.contractorPhone2
    private String contractorPhone3;                  // ContractMaster.contractorPhone3
    private String contractorMobile;                  // ContractMaster.contractorMobile | GA: contractorMobile
    private String contractorMobile2;                 // ContractMaster.contractorMobile2
    private String contractorMobile3;                 // ContractMaster.contractorMobile3
    private String contractorEmail;                   // ContractMaster.contractorEmail | GA: contractorEmail
    private String contractorZipCode;                 // ContractMaster.contractorZipCode | GA: contractorZipCode
    private String contractorAddress1;                // ContractMaster.contractorAddress1 | GA: contractor2
    private String contractorAddress2;                // ContractMaster.contractorAddress2 | GA: contractorDetail
    private String contractorJob;                     // ContractMaster.contractorJob
    private Long insuredCustomerNumber;               // ContractMaster.insuredCustomerNumber
    private String insuredType;                       // ContractMaster.insuredType | GA: insuredCategory
    private String insuredName;                       // ContractMaster.insuredName | GA: insured
    private String insuredCeoName;                    // ContractMaster.insuredCeoName
    private String insuredResidentNumber;             // ContractMaster.insuredResidentNumber | GA: insuredResidentNumber
    private String insuredForeignerType;              // ContractMaster.insuredForeignerType
    private String insuredPhone;                      // ContractMaster.insuredPhone | GA: insuredPhoneNumber
    private String insuredPhone2;                     // ContractMaster.insuredPhone2
    private String insuredPhone3;                     // ContractMaster.insuredPhone3
    private String insuredMobile;                     // ContractMaster.insuredMobile | GA: insuredMobile
    private String insuredMobile2;                    // ContractMaster.insuredMobile2
    private String insuredMobile3;                    // ContractMaster.insuredMobile3
    private String insuredEmail;                      // ContractMaster.insuredEmail | GA: insuredEmail
    private String insuredZipCode;                    // ContractMaster.insuredZipCode | GA: insuredZipCode
    private String insuredAddress;                    // ContractMaster.insuredAddress | GA: insured2
    private String insuredDetailAddress;              // ContractMaster.insuredDetailAddress | GA: insuredDetail
    private String insuredJob;                        // ContractMaster.insuredJob
    private String contractorRelation;                // ContractMaster.contractorRelation
    private String desiredTransferDate;               // ContractMaster.desiredTransferDate
    private String transferDate;                      // ContractMaster.transferDate | GA: transferDate
    private String bankName;                          // ContractMaster.bankName
    private String accountNumber;                     // ContractMaster.accountNumber
    private String accountHolder;                     // ContractMaster.accountHolder
    private String accountHolderResidentNumber;       // ContractMaster.accountHolderResidentNumber
    private String virtualAccount;                    // ContractMaster.virtualAccount
    private String contractTransferType;              // ContractMaster.contractTransferType
    private String endorsementType;                   // ContractMaster.endorsementType
    private String receiptStatus;                     // ContractMaster.receiptStatus
    private Double adjustmentRate;                    // ContractMaster.adjustmentRate
    private Double productConversionRate;             // ContractMaster.productConversionRate
    private String nextMonthCommissionApplyYn;        // ContractMaster.nextMonthCommissionApplyYn
    private String prepaymentYn;                      // ContractMaster.prepaymentYn
    private Integer prepaymentMonths;                 // ContractMaster.prepaymentMonths
    private String contractConcept;                   // ContractMaster.contractConcept
    private Integer closingId;                        // ContractMaster.closingId
    private Integer selfContractInfo;                 // ContractMaster.selfContractInfo
    private Integer highValueContractYn;              // ContractMaster.highValueContractYn
    private String renewalYn;                         // ContractMaster.renewalYn
    private String mobileContractYn;                  // ContractMaster.mobileContractYn
    private Long privacyConsentId;                    // ContractMaster.privacyConsentId
    private String remarks;                           // ContractMaster.remarks | GA: remarks
    private Integer contractId;                       // ContractMaster.contractId
    private String insurerCollectionAgentCode;        // ContractMaster.insurerCollectionAgentCode
    private String insurerCollectionEmployeeCode;     // ContractMaster.insurerCollectionEmployeeCode
    private String statusChangeDate;                  // ContractMaster.statusChangeDate | GA: statusChangeDate
    private String transferOutDate;                   // ContractMaster.transferOutDate
    private String transferInDate;                    // ContractMaster.transferInDate

    private String recruitEmployeeName;               // 모집사원명 | Employee.employeeName
    private String collectionEmployeeName;            // 수금사원명 | Employee.employeeName
    private String insuranceCompanyName;              // 보험사명 | SY_HRCODE
    private String businessUnitName;                  // 사업단 | SyClosingEmployeeMaster.businessUnitName
    private String headquartersName;                  // 본부 | SyClosingEmployeeMaster.headquartersName
    private String subBranchName;                     // 지점 | SyClosingEmployeeMaster.subBranchName
    private String centerName;                        // 센터(팀) | SyClosingEmployeeMaster.name
    private String teamName;                          // 팀 | SyClosingEmployeeMaster.teamName

    public Dto0_ContractMaster(NewContractMaster n) {
        this.insuranceCompanyCode = n.getInsuranceCompanyCode();
        this.policyNumber = n.getPolicyNumber();
        this.contractDate = n.getContractDate();
        this.contractType = n.getContractType();
        this.insuranceTypeCode = n.getInsuranceTypeCode();
        this.insuranceTypeDetail = n.getInsuranceTypeDetail();
        this.productName = n.getProductName();
        this.paymentCycle = n.getPaymentMethod();
        this.collectionMethod = n.getCollectionMethod();
        this.insurancePeriod = n.getInsurancePeriod();
        this.lastPaymentDate = n.getLastPaymentDate();
        this.lastPaymentMonth = n.getLastPaymentMonth();
        this.contractStatus = n.getContractStatus();
        this.contractStatusInsurer = n.getContractStatusInsurer();
        this.contractDetailStatus = n.getContractDetailStatus();
        this.originalPremium = n.getOriginalPremium() != null ? n.getOriginalPremium().longValue() : null;
        this.monthlyPremium = n.getMonthlyPremium() != null ? n.getMonthlyPremium().longValue() : null;
        this.monthlyConvertedPremium = n.getMonthlyConvertedPremium() != null ? n.getMonthlyConvertedPremium().longValue() : null;
        this.convertedP1stYear = n.getConvertedP1stYear() != null ? n.getConvertedP1stYear().longValue() : null;
        this.convertedP2ndYear = n.getConvertedP2ndYear() != null ? n.getConvertedP2ndYear().longValue() : null;
        this.convertedP3rdYear = n.getConvertedP3rdYear() != null ? n.getConvertedP3rdYear().longValue() : null;
        this.insurerConvertedP1stYear = n.getInsurerConvertedP1stYear() != null ? n.getInsurerConvertedP1stYear().longValue() : null;
        this.mc1stYear = n.getMc1stYear() != null ? n.getMc1stYear().longValue() : null;
        this.insuranceAmount = n.getInsuranceAmount() != null ? n.getInsuranceAmount().longValue() : null;
        this.recruitEmployeeCode = n.getRecruitEmployeeCode();
        this.recruitEmployeeName = n.getRecruitEmployeeName();
        this.contractorName = n.getContractorName();
        this.insuredName = n.getInsuredName();
        this.expiryDate = n.getExpiryDate();
        this.remarks = n.getRemarks();
        this.lastPaymentInstallment = n.getLastInstallment() != null ? Long.parseLong(n.getLastInstallment().replaceAll("[^0-9]", "").isEmpty() ? "0" : n.getLastInstallment().replaceAll("[^0-9]", "")) : null;
        this.paymentDueName = n.getPaymentPeriod();
    }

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
        this.firstPremium = this.originalPremium; // GA: 납입보험료 = 초회보험료 (보종별 집계용)
        // GA에 월납P 컬럼 없음 → 월납이면 납입보험료 그대로, 아니면 납입보험료/납입주기
        String pm = ga.getPaymentMethod();
        if (this.originalPremium != null && pm != null) {
            switch (pm) {
                case "월납": this.monthlyPremium = this.originalPremium; break;
                case "2월납": this.monthlyPremium = Math.round(this.originalPremium / 2.0); break;
                case "3월납": this.monthlyPremium = Math.round(this.originalPremium / 3.0); break;
                case "6월납": this.monthlyPremium = Math.round(this.originalPremium / 6.0); break;
                case "연납": case "년납": this.monthlyPremium = Math.round(this.originalPremium / 12.0); break;
                default: this.monthlyPremium = 0L; break;
            }
        }
        this.actualPremium = ga.getAmount();
        this.convertedP1stYear = ga.getConvertedPremium() != null ? ga.getConvertedPremium().longValue() : null;
        this.convertedP2ndYear = ga.getConvertedPremium2() != null ? ga.getConvertedPremium2().longValue() : null;
        this.convertedP3rdYear = ga.getConvertedPremium3() != null ? ga.getConvertedPremium3().longValue() : null;
        // 환산(전체) = 환산보험료 1차+2차+3차 합산 (사업단DATA 영업일보에서 사용)
        this.totalConvertedPremium = (this.convertedP1stYear != null ? this.convertedP1stYear : 0)
                + (this.convertedP2ndYear != null ? this.convertedP2ndYear : 0)
                + (this.convertedP3rdYear != null ? this.convertedP3rdYear : 0);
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

    /**
     * ContractMasterGa2V(계약마스터_GA_2V 뷰)로부터 생성 — 영업일보 사업단 모드용
     */
    public Dto0_ContractMaster(ContractMasterGa2V ga) {
        this.insuranceCompanyCode = ga.getInsuranceCompanyCode();
        this.insuranceCompanyName = ga.getInsuranceCompanyName();
        this.insuranceTypeCode = ga.getInsurerType();
        this.policyNumber = ga.getPolicyNumber();
        this.contractCode = ga.getContractCode();
        this.contractDate = ga.getContractDate();
        this.contractStatus = ga.getContractStatus();
        this.contractType = ga.getContractType();
        this.contractorName = ga.getContractorName();
        this.insuredName = ga.getInsuredName();
        this.productGroup = ga.getProductGroup();
        this.productCode = ga.getProductCode();
        this.productName = ga.getProductName();
        this.paymentCycle = ga.getPaymentMethod();
        this.originalPremium = ga.getPaidPremium() != null ? ga.getPaidPremium().longValue() : null;
        this.convertedP1stYear = ga.getConvertedPremium() != null ? ga.getConvertedPremium().longValue() : null;
        this.monthlyConvertedPremium = ga.getMonthlyConvertedPremium();
        this.recruitEmployeeCode = ga.getRecruitEmployeeCode();
        this.recruitEmployeeName = ga.getRecruitEmployeeName();
        this.collectionEmployeeCode = ga.getCollectionEmployeeCode();
        this.collectionEmployeeName = ga.getCollectionEmployeeName();
        this.businessUnitName = ga.getBusinessUnitName();
        this.headquartersName = ga.getHeadquartersName();
        this.subBranchName = ga.getBranchName();
        this.lastPaymentMonth = ga.getLastPaymentMonth();
        this.vehicleNumber = ga.getVehicleNumber();
    }
}
