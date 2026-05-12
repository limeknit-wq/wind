package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import lombok.Data;

@Data
public class Dto0_ContractMasterGa {

    private Integer contractCode;
    private String recruitEmployeeCode;
    private String collectionEmployeeCode;
    private String contractType;
    private String policyNumber;
    private String partnerCompany;
    private String insuranceTypeCode;
    private String insuranceTypeDetail;
    private String productCategory;
    private String insuranceProductCode;
    private String productCode;
    private String productName;
    private String category;
    private String contractStatus;
    private Integer paidPremium;
    private Integer convertedPremium;
    private Integer convertedPremium2;
    private Integer convertedPremium3;
    private Integer Rate;
    private String contractDate;
    private String DateValue;
    private String maturityDate;
    private String insurance;
    private String insuranceCategory;
    private String colUnnamed;
    private String transferDate;
    private String collectionMethod;
    private String paymentMethod;
    private String colUnnamed2;
    private String categoryAlt;
    private Integer paymentInstallment;
    private String contractor;
    private String contractorType;
    private String contractorResidentNumber;
    private String contractorMobile;
    private String contractorPhone;
    private String contractorZipCode;
    private String contractor2;
    private String contractorDetail;
    private String contractorZipCode2;
    private String contractor3;
    private String contractorTelephone;
    private String contractorEmail;
    private String contractorMail;
    private String insured;
    private String insuredCategory;
    private String insuredResidentNumber;
    private String insuredMobile;
    private String insuredPhoneNumber;
    private String insuredZipCode;
    private String insured2;
    private String insuredDetail;
    private String insuredZipCode2;
    private String insured3;
    private String insuredTelephone;
    private String insuredEmail;
    private String insuredMail;
    private String businessRegistrationNumber;
    private String vehicleNumber;
    private String colUnnamed3;
    private Integer Installment;
    private String statusChangeDate;
    private String contractRegistrationCategory;
    private String collectionApplyDate;
    private String lastPaymentMonth;
    private String lastPayDate;
    private String FamilyYn;
    private String DateValue2;
    private String registrar;
    private String modifier;
    private String remarks;
    private Long Amount;
    private String contractDetailStatus;
    private String Contract;
    private String colUnnamed4;
    private String insuredAlt;
    private String insuredCategoryAlt;
    private String InsuredBirthDate;
    private String insuredTelephoneAlt;
    private String insuredZipCodeAlt;
    private String insured2Alt;
    private String insuredDetailAlt;
    private String policyNumberAlt;
    private String dBContractYn;
    private String RegisterDate;

    // 월납화보험료 (paidPremium / 납입주기계수 — MegaNet SP 동적 계산 재현)
    private Long monthlyConvertedPremium;

    // 조인 enrichment 필드 (서비스에서 설정)
    private String recruitEmployeeName;
    private String collectionEmployeeName;
    private String insuranceCompanyName;
    // 조직계층 enrichment
    private String businessUnitName;
    private String headquartersName;
    private String subBranchName;
    private String centerName;
    private String teamName;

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
