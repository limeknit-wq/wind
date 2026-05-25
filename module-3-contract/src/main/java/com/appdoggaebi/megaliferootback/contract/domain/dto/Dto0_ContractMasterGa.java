package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import lombok.Data;

@Data
public class Dto0_ContractMasterGa {

    private Integer contractCode;                   // ContractMasterGa.contractCode
    private String recruitEmployeeCode;             // ContractMasterGa.recruitEmployeeCode
    private String collectionEmployeeCode;          // ContractMasterGa.collectionEmployeeCode
    private String contractType;                    // ContractMasterGa.contractType
    private String policyNumber;                    // ContractMasterGa.policyNumber
    private String partnerCompany;                  // ContractMasterGa.partnerCompany
    private String insuranceTypeCode;               // ContractMasterGa.insuranceTypeCode
    private String insuranceTypeDetail;             // ContractMasterGa.insuranceTypeDetail
    private String productCategory;                 // ContractMasterGa.productCategory
    private String insuranceProductCode;            // ContractMasterGa.insuranceProductCode
    private String productCode;                     // ContractMasterGa.productCode
    private String productName;                     // ContractMasterGa.productName
    private String category;                        // ContractMasterGa.category
    private String contractStatus;                  // ContractMasterGa.contractStatus
    private Integer paidPremium;                    // ContractMasterGa.paidPremium
    private Integer convertedPremium;               // ContractMasterGa.convertedPremium
    private Integer convertedPremium2;              // ContractMasterGa.convertedPremium2
    private Integer convertedPremium3;              // ContractMasterGa.convertedPremium3
    private Integer Rate;                           // ContractMasterGa.Rate
    private String contractDate;                    // ContractMasterGa.contractDate
    private String DateValue;                       // ContractMasterGa.DateValue
    private String maturityDate;                    // ContractMasterGa.maturityDate
    private String insurance;                       // ContractMasterGa.insurance
    private String insuranceCategory;               // ContractMasterGa.insuranceCategory
    private String colUnnamed;                      // ContractMasterGa.colUnnamed
    private String transferDate;                    // ContractMasterGa.transferDate
    private String collectionMethod;                // ContractMasterGa.collectionMethod
    private String paymentMethod;                   // ContractMasterGa.paymentMethod
    private String colUnnamed2;                     // ContractMasterGa.colUnnamed2
    private String categoryAlt;                     // ContractMasterGa.paymentCategory
    private Integer paymentInstallment;             // ContractMasterGa.paymentInstallment
    private String contractor;                      // ContractMasterGa.contractor
    private String contractorType;                  // ContractMasterGa.contractorType
    private String contractorResidentNumber;        // ContractMasterGa.contractorResidentNumber
    private String contractorMobile;                // ContractMasterGa.contractorMobile
    private String contractorPhone;                 // ContractMasterGa.contractorPhone
    private String contractorZipCode;               // ContractMasterGa.contractorZipCode
    private String contractor2;                     // ContractMasterGa.contractor2
    private String contractorDetail;                // ContractMasterGa.contractorDetail
    private String contractorZipCode2;              // ContractMasterGa.contractorZipCode2
    private String contractor3;                     // ContractMasterGa.contractor3
    private String contractorTelephone;             // ContractMasterGa.contractorTelephone
    private String contractorEmail;                 // ContractMasterGa.contractorEmail
    private String contractorMail;                  // ContractMasterGa.contractorMail
    private String insured;                         // ContractMasterGa.insured
    private String insuredCategory;                 // ContractMasterGa.insuredCategory
    private String insuredResidentNumber;            // ContractMasterGa.insuredResidentNumber
    private String insuredMobile;                   // ContractMasterGa.insuredMobile
    private String insuredPhoneNumber;              // ContractMasterGa.insuredPhoneNumber
    private String insuredZipCode;                  // ContractMasterGa.insuredZipCode
    private String insured2;                        // ContractMasterGa.insured2
    private String insuredDetail;                   // ContractMasterGa.insuredDetail
    private String insuredZipCode2;                 // ContractMasterGa.insuredZipCode2
    private String insured3;                        // ContractMasterGa.insured3
    private String insuredTelephone;                // ContractMasterGa.insuredTelephone
    private String insuredEmail;                    // ContractMasterGa.insuredEmail
    private String insuredMail;                     // ContractMasterGa.insuredMail
    private String businessRegistrationNumber;      // ContractMasterGa.businessRegistrationNumber
    private String vehicleNumber;                   // ContractMasterGa.vehicleNumber
    private String colUnnamed3;                     // ContractMasterGa.colUnnamed3
    private Integer Installment;                    // ContractMasterGa.Installment
    private String statusChangeDate;                // ContractMasterGa.statusChangeDate
    private String contractRegistrationCategory;    // ContractMasterGa.contractRegistrationCategory
    private String collectionApplyDate;             // ContractMasterGa.collectionApplyDate
    private String lastPaymentMonth;                // ContractMasterGa.lastPaymentMonth
    private String lastPayDate;                     // ContractMasterGa.lastPayDate
    private String FamilyYn;                        // ContractMasterGa.FamilyYn
    private String DateValue2;                      // ContractMasterGa.DateValue2
    private String registrar;                       // ContractMasterGa.registrar
    private String modifier;                        // ContractMasterGa.modifier
    private String remarks;                         // ContractMasterGa.remarks
    private Long Amount;                            // ContractMasterGa.Amount
    private String contractDetailStatus;            // ContractMasterGa.contractDetailStatus
    private String Contract;                        // ContractMasterGa.Contract
    private String colUnnamed4;                     // ContractMasterGa.colUnnamed4
    private String insuredAlt;                      // ContractMasterGa.insuredAlt
    private String insuredCategoryAlt;              // ContractMasterGa.insuredCategoryAlt
    private String InsuredBirthDate;                // ContractMasterGa.InsuredBirthDate
    private String insuredTelephoneAlt;             // ContractMasterGa.insuredTelephoneAlt
    private String insuredZipCodeAlt;               // ContractMasterGa.insuredZipCodeAlt
    private String insured2Alt;                     // ContractMasterGa.insured2Alt
    private String insuredDetailAlt;                // ContractMasterGa.insuredDetailAlt
    private String policyNumberAlt;                 // ContractMasterGa.policyNumberAlt
    private String dBContractYn;                    // ContractMasterGa.dBContractYn
    private String RegisterDate;                    // ContractMasterGa.RegisterDate

    private Long monthlyConvertedPremium;            // paidPremium / 납입주기계수(paymentMethod)

    private String recruitEmployeeName;             // 모집사원명 | Employee.employeeName
    private String collectionEmployeeName;          // 수금사원명 | Employee.employeeName
    private String insuranceCompanyName;            // 보험사명 | SY_HRCODE
    private String businessUnitName;                // 사업단 | SyClosingEmployeeMaster.businessUnitName
    private String headquartersName;                // 본부 | SyClosingEmployeeMaster.headquartersName
    private String subBranchName;                   // 지점 | SyClosingEmployeeMaster.subBranchName
    private String centerName;                      // 센터(팀) | SyClosingEmployeeMaster.name
    private String teamName;                        // 팀 | SyClosingEmployeeMaster.teamName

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
        // MegaNet 기준: 일시납은 120(10년)으로 나눔 (월단위 환산)
        if (this.paidPremium != null && this.paidPremium > 0) {
            int divisor = 1; // 기본값: 월납
            if (this.paymentMethod != null) {
                divisor = switch (this.paymentMethod) {
                    case "월납" -> 1;
                    case "2월납", "2개월납" -> 2;
                    case "3월납", "3개월납" -> 3;
                    case "6월납", "6개월납" -> 6;
                    case "연납", "년납" -> 12;
                    case "일시납" -> 120;
                    default -> 1; // 알 수 없는 납입방법은 월납으로 처리
                };
            }
            this.monthlyConvertedPremium = (long) this.paidPremium / divisor;
        }
    }
}
