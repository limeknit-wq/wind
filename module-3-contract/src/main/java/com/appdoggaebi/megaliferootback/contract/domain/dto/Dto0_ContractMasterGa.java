package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import lombok.Data;

@Data
public class Dto0_ContractMasterGa {

    private Integer contractCode;                   // ← ContractMasterGa.contractCode (계약마스터_GA.계약코드)
    private String recruitEmployeeCode;             // ← ContractMasterGa.recruitEmployeeCode (계약마스터_GA.모집사원코드)
    private String collectionEmployeeCode;          // ← ContractMasterGa.collectionEmployeeCode (계약마스터_GA.수금사원코드)
    private String contractType;                    // ← ContractMasterGa.contractType (계약마스터_GA.계약구분)
    private String policyNumber;                    // ← ContractMasterGa.policyNumber (계약마스터_GA.증권번호)
    private String partnerCompany;                  // ← ContractMasterGa.partnerCompany (계약마스터_GA.제휴사)
    private String insuranceTypeCode;               // ← ContractMasterGa.insuranceTypeCode (계약마스터_GA.보종코드)
    private String insuranceTypeDetail;             // ← ContractMasterGa.insuranceTypeDetail (계약마스터_GA.보종상세)
    private String productCategory;                 // ← ContractMasterGa.productCategory (계약마스터_GA.상품종류)
    private String insuranceProductCode;            // ← ContractMasterGa.insuranceProductCode (계약마스터_GA.보험사상품코드)
    private String productCode;                     // ← ContractMasterGa.productCode (계약마스터_GA.상품코드)
    private String productName;                     // ← ContractMasterGa.productName (계약마스터_GA.상품명)
    private String category;                        // ← ContractMasterGa.category (계약마스터_GA.구분)
    private String contractStatus;                  // ← ContractMasterGa.contractStatus (계약마스터_GA.계약상태)
    private Integer paidPremium;                    // ← ContractMasterGa.paidPremium (계약마스터_GA.납입보험료)
    private Integer convertedPremium;               // ← ContractMasterGa.convertedPremium (계약마스터_GA.환산보험료)
    private Integer convertedPremium2;              // ← ContractMasterGa.convertedPremium2 (계약마스터_GA.환산보험료2차)
    private Integer convertedPremium3;              // ← ContractMasterGa.convertedPremium3 (계약마스터_GA.환산보험료3차)
    private Integer Rate;                           // ← ContractMasterGa.Rate (계약마스터_GA.효율성적)
    private String contractDate;                    // ← ContractMasterGa.contractDate (계약마스터_GA.계약일자)
    private String DateValue;                       // ← ContractMasterGa.DateValue (계약마스터_GA.개시일자)
    private String maturityDate;                    // ← ContractMasterGa.maturityDate (계약마스터_GA.만기일자)
    private String insurance;                       // ← ContractMasterGa.insurance (계약마스터_GA.보험만기)
    private String insuranceCategory;               // ← ContractMasterGa.insuranceCategory (계약마스터_GA.보험만기구분)
    private String colUnnamed;                      // ← ContractMasterGa.colUnnamed (계약마스터_GA.초회납일)
    private String transferDate;                    // ← ContractMasterGa.transferDate (계약마스터_GA.이체일자)
    private String collectionMethod;                // ← ContractMasterGa.collectionMethod (계약마스터_GA.수금방법)
    private String paymentMethod;                   // ← ContractMasterGa.paymentMethod (계약마스터_GA.납입방법)
    private String colUnnamed2;                     // ← ContractMasterGa.colUnnamed2 (계약마스터_GA.납입기간)
    private String categoryAlt;                     // ← ContractMasterGa.paymentCategory (계약마스터_GA.납입구분)
    private Integer paymentInstallment;             // ← ContractMasterGa.paymentInstallment (계약마스터_GA.납입회차)
    private String contractor;                      // ← ContractMasterGa.contractor (계약마스터_GA.계약자)
    private String contractorType;                  // ← ContractMasterGa.contractorType (계약마스터_GA.계약자구분)
    private String contractorResidentNumber;        // ← ContractMasterGa.contractorResidentNumber (계약마스터_GA.계약자주민번호)
    private String contractorMobile;                // ← ContractMasterGa.contractorMobile (계약마스터_GA.계약자휴대폰)
    private String contractorPhone;                 // ← ContractMasterGa.contractorPhone (계약마스터_GA.계약자전화번호)
    private String contractorZipCode;               // ← ContractMasterGa.contractorZipCode (계약마스터_GA.계약자우편번호)
    private String contractor2;                     // ← ContractMasterGa.contractor2 (계약마스터_GA.계약자집주소)
    private String contractorDetail;                // ← ContractMasterGa.contractorDetail (계약마스터_GA.계약자집상세주소)
    private String contractorZipCode2;              // ← ContractMasterGa.contractorZipCode2 (계약마스터_GA.계약자직장우편번호)
    private String contractor3;                     // ← ContractMasterGa.contractor3 (계약마스터_GA.계약자직장주소)
    private String contractorTelephone;             // ← ContractMasterGa.contractorTelephone (계약마스터_GA.계약자직장전화)
    private String contractorEmail;                 // ← ContractMasterGa.contractorEmail (계약마스터_GA.계약자이메일)
    private String contractorMail;                  // ← ContractMasterGa.contractorMail (계약마스터_GA.계약자우편물수령)
    private String insured;                         // ← ContractMasterGa.insured (계약마스터_GA.피보험자)
    private String insuredCategory;                 // ← ContractMasterGa.insuredCategory (계약마스터_GA.피보험자구분)
    private String insuredResidentNumber;            // ← ContractMasterGa.insuredResidentNumber (계약마스터_GA.피보험자주민번호)
    private String insuredMobile;                   // ← ContractMasterGa.insuredMobile (계약마스터_GA.피보험자휴대폰)
    private String insuredPhoneNumber;              // ← ContractMasterGa.insuredPhoneNumber (계약마스터_GA.피보험자전화번호)
    private String insuredZipCode;                  // ← ContractMasterGa.insuredZipCode (계약마스터_GA.피보험자우편번호)
    private String insured2;                        // ← ContractMasterGa.insured2 (계약마스터_GA.피보험자집주소)
    private String insuredDetail;                   // ← ContractMasterGa.insuredDetail (계약마스터_GA.피보험자집상세주소)
    private String insuredZipCode2;                 // ← ContractMasterGa.insuredZipCode2 (계약마스터_GA.피보험자직장우편번호)
    private String insured3;                        // ← ContractMasterGa.insured3 (계약마스터_GA.피보험자직장주소)
    private String insuredTelephone;                // ← ContractMasterGa.insuredTelephone (계약마스터_GA.피보험자직장전화)
    private String insuredEmail;                    // ← ContractMasterGa.insuredEmail (계약마스터_GA.피보험자이메일)
    private String insuredMail;                     // ← ContractMasterGa.insuredMail (계약마스터_GA.피보험자우편물수령)
    private String businessRegistrationNumber;      // ← ContractMasterGa.businessRegistrationNumber (계약마스터_GA.사업자등록번호)
    private String vehicleNumber;                   // ← ContractMasterGa.vehicleNumber (계약마스터_GA.차량번호)
    private String colUnnamed3;                     // ← ContractMasterGa.colUnnamed3 (계약마스터_GA.지역)
    private Integer Installment;                    // ← ContractMasterGa.Installment (계약마스터_GA.보류회차)
    private String statusChangeDate;                // ← ContractMasterGa.statusChangeDate (계약마스터_GA.상태변경일자)
    private String contractRegistrationCategory;    // ← ContractMasterGa.contractRegistrationCategory (계약마스터_GA.계약등록구분)
    private String collectionApplyDate;             // ← ContractMasterGa.collectionApplyDate (계약마스터_GA.수납적용일자)
    private String lastPaymentMonth;                // ← ContractMasterGa.lastPaymentMonth (계약마스터_GA.최종납입월도)
    private String lastPayDate;                     // ← ContractMasterGa.lastPayDate (계약마스터_GA.최종납입일자)
    private String FamilyYn;                        // ← ContractMasterGa.FamilyYn (계약마스터_GA.본인가족여부)
    private String DateValue2;                      // ← ContractMasterGa.DateValue2 (계약마스터_GA.부활일자)
    private String registrar;                       // ← ContractMasterGa.registrar (계약마스터_GA.등록자)
    private String modifier;                        // ← ContractMasterGa.modifier (계약마스터_GA.수정자)
    private String remarks;                         // ← ContractMasterGa.remarks (계약마스터_GA.비고)
    private Long Amount;                            // ← ContractMasterGa.Amount (계약마스터_GA.실납입금액)
    private String contractDetailStatus;            // ← ContractMasterGa.contractDetailStatus (계약마스터_GA.계약상세상태)
    private String Contract;                        // ← ContractMasterGa.Contract (계약마스터_GA.이관계약)
    private String colUnnamed4;                     // ← ContractMasterGa.colUnnamed4 (계약마스터_GA.세제적격)
    private String insuredAlt;                      // ← ContractMasterGa.insuredAlt (계약마스터_GA.종피보험자)
    private String insuredCategoryAlt;              // ← ContractMasterGa.insuredCategoryAlt (계약마스터_GA.종피보험자구분)
    private String InsuredBirthDate;                // ← ContractMasterGa.InsuredBirthDate (계약마스터_GA.종피보험자생년월일)
    private String insuredTelephoneAlt;             // ← ContractMasterGa.insuredTelephoneAlt (계약마스터_GA.종피보험자휴대전화)
    private String insuredZipCodeAlt;               // ← ContractMasterGa.insuredZipCodeAlt (계약마스터_GA.종피보험자우편번호)
    private String insured2Alt;                     // ← ContractMasterGa.insured2Alt (계약마스터_GA.종피보험자집주소)
    private String insuredDetailAlt;                // ← ContractMasterGa.insuredDetailAlt (계약마스터_GA.종피보험자집상세주소)
    private String policyNumberAlt;                 // ← ContractMasterGa.policyNumberAlt (계약마스터_GA.구증권번호)
    private String dBContractYn;                    // ← ContractMasterGa.dBContractYn (계약마스터_GA.DB계약적용여부)
    private String RegisterDate;                    // ← ContractMasterGa.RegisterDate (계약마스터_GA.간편등록일자)

    // 월납화보험료 (paidPremium / 납입주기계수 — MegaNet SP 동적 계산 재현)
    private Long monthlyConvertedPremium;            // ← [계산] paidPremium / paymentMethod 납입주기계수

    // 조인 enrichment 필드 (서비스에서 설정)
    private String recruitEmployeeName;             // ← [enrichment] Employee.employeeName lookup by recruitEmployeeCode (사원마스터.사원명)
    private String collectionEmployeeName;          // ← [enrichment] Employee.employeeName lookup by collectionEmployeeCode (사원마스터.사원명)
    private String insuranceCompanyName;            // ← [enrichment] 보험사명 캐시 lookup by partnerCompany
    // 조직계층 enrichment
    private String businessUnitName;                // ← [enrichment] 마감사원마스터 조직계층 사업단명
    private String headquartersName;                // ← [enrichment] 마감사원마스터 조직계층 본부명
    private String subBranchName;                   // ← [enrichment] 마감사원마스터 조직계층 지점명
    private String centerName;                      // ← [enrichment] 마감사원마스터 조직계층 센터명
    private String teamName;                        // ← [enrichment] 마감사원마스터 조직계층 팀명

    public Dto0_ContractMasterGa(ContractMasterGa entity) {
        this.contractCode = entity.getContractCode();
        this.recruitEmployeeCode = entity.getRecruitEmployeeCode();
        this.collectionEmployeeCode = entity.getCollectionEmployeeCode();
        this.contractType = entity.getContractType();
        this.policyNumber = entity.getPolicyNumber();
        this.partnerCompany = entity.getPartnerCompany();
        this.insuranceTypeCode = entity.getInsuranceTypeCode();
        this.insuranceTypeDetail = entity.getInsuranceTypeDetail();
        this.productCategory = entity.getProductCategory();
        this.insuranceProductCode = entity.getInsuranceProductCode();
        this.productCode = entity.getProductCode();
        this.productName = entity.getProductName();
        this.category = entity.getCategory();
        this.contractStatus = entity.getContractStatus();
        this.paidPremium = entity.getPaidPremium();
        this.convertedPremium = entity.getConvertedPremium();
        this.convertedPremium2 = entity.getConvertedPremium2();
        this.convertedPremium3 = entity.getConvertedPremium3();
        this.Rate = entity.getRate();
        this.contractDate = entity.getContractDate();
        this.DateValue = entity.getDateValue();
        this.maturityDate = entity.getMaturityDate();
        this.insurance = entity.getInsurance();
        this.insuranceCategory = entity.getInsuranceCategory();
        this.colUnnamed = entity.getColUnnamed();
        this.transferDate = entity.getTransferDate();
        this.collectionMethod = entity.getCollectionMethod();
        this.paymentMethod = entity.getPaymentMethod();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.categoryAlt = entity.getPaymentCategory();
        this.paymentInstallment = entity.getPaymentInstallment();
        this.contractor = entity.getContractor();
        this.contractorType = entity.getContractorType();
        this.contractorResidentNumber = entity.getContractorResidentNumber();
        this.contractorMobile = entity.getContractorMobile();
        this.contractorPhone = entity.getContractorPhone();
        this.contractorZipCode = entity.getContractorZipCode();
        this.contractor2 = entity.getContractor2();
        this.contractorDetail = entity.getContractorDetail();
        this.contractorZipCode2 = entity.getContractorZipCode2();
        this.contractor3 = entity.getContractor3();
        this.contractorTelephone = entity.getContractorTelephone();
        this.contractorEmail = entity.getContractorEmail();
        this.contractorMail = entity.getContractorMail();
        this.insured = entity.getInsured();
        this.insuredCategory = entity.getInsuredCategory();
        this.insuredResidentNumber = entity.getInsuredResidentNumber();
        this.insuredMobile = entity.getInsuredMobile();
        this.insuredPhoneNumber = entity.getInsuredPhoneNumber();
        this.insuredZipCode = entity.getInsuredZipCode();
        this.insured2 = entity.getInsured2();
        this.insuredDetail = entity.getInsuredDetail();
        this.insuredZipCode2 = entity.getInsuredZipCode2();
        this.insured3 = entity.getInsured3();
        this.insuredTelephone = entity.getInsuredTelephone();
        this.insuredEmail = entity.getInsuredEmail();
        this.insuredMail = entity.getInsuredMail();
        this.businessRegistrationNumber = entity.getBusinessRegistrationNumber();
        this.vehicleNumber = entity.getVehicleNumber();
        this.colUnnamed3 = entity.getColUnnamed3();
        this.Installment = entity.getInstallment();
        this.statusChangeDate = entity.getStatusChangeDate();
        this.contractRegistrationCategory = entity.getContractRegistrationCategory();
        this.collectionApplyDate = entity.getCollectionApplyDate();
        this.lastPaymentMonth = entity.getLastPaymentMonth();
        this.lastPayDate = entity.getLastPayDate();
        this.FamilyYn = entity.getFamilyYn();
        this.DateValue2 = entity.getDateValue2();
        this.registrar = entity.getRegistrar();
        this.modifier = entity.getModifier();
        this.remarks = entity.getRemarks();
        this.Amount = entity.getAmount();
        this.contractDetailStatus = entity.getContractDetailStatus();
        this.Contract = entity.getContract();
        this.colUnnamed4 = entity.getColUnnamed4();
        this.insuredAlt = entity.getInsuredAlt();
        this.insuredCategoryAlt = entity.getInsuredCategoryAlt();
        this.InsuredBirthDate = entity.getInsuredBirthDate();
        this.insuredTelephoneAlt = entity.getInsuredTelephoneAlt();
        this.insuredZipCodeAlt = entity.getInsuredZipCodeAlt();
        this.insured2Alt = entity.getInsured2Alt();
        this.insuredDetailAlt = entity.getInsuredDetailAlt();
        this.policyNumberAlt = entity.getPolicyNumberAlt();
        this.dBContractYn = entity.getDBContractYn();
        this.RegisterDate = entity.getRegisterDate();

        // 월납화보험료 계산: paidPremium / 납입주기계수
        if (this.paidPremium != null && this.paidPremium > 0 && this.paymentMethod != null) {
            int divisor = switch (this.paymentMethod) {
                case "월납" -> 1;
                case "2월납", "2개월납" -> 2;
                case "3월납", "3개월납" -> 3;
                case "6월납", "6개월납" -> 6;
                case "연납", "년납" -> 12;
                default -> 0; // 일시납 등은 0
            };
            this.monthlyConvertedPremium = divisor > 0 ? (long) this.paidPremium / divisor : 0L;
        }
    }
}
