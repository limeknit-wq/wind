package com.appdoggaebi.megaliferootback.contract.controller.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import jakarta.validation.constraints.NotNull;

import java.time.LocalDateTime;

public record ContractGaRegisterRequest(
        @NotNull Integer contractCode,
        String recruitEmployeeCode,
        String collectionEmployeeCode,
        String contractType,
        String policyNumber,
        String partnerCompany,
        String insuranceTypeCode,
        String insuranceTypeDetail,
        String productCategory,
        String insuranceProductCode,
        String productCode,
        String productName,
        String category,
        String contractStatus,
        Integer paidPremium,
        Integer convertedPremium,
        Integer convertedPremium2,
        Integer convertedPremium3,
        Integer rate,
        String contractDate,
        String dateValue,
        String maturityDate,
        String insurance,
        String insuranceCategory,
        String colUnnamed,
        String transferDate,
        String collectionMethod,
        String paymentMethod,
        String colUnnamed2,
        String paymentCategory,
        Integer paymentInstallment,
        String contractor,
        String contractorType,
        String contractorResidentNumber,
        String contractorMobile,
        String contractorPhone,
        String contractorZipCode,
        String contractor2,
        String contractorDetail,
        String contractorZipCode2,
        String contractor3,
        String contractorTelephone,
        String contractorEmail,
        String contractorMail,
        String insured,
        String insuredCategory,
        String insuredResidentNumber,
        String insuredMobile,
        String insuredPhoneNumber,
        String insuredZipCode,
        String insured2,
        String insuredDetail,
        String insuredZipCode2,
        String insured3,
        String insuredTelephone,
        String insuredEmail,
        String insuredMail,
        String businessRegistrationNumber,
        String vehicleNumber,
        String colUnnamed3,
        Integer installment,
        String statusChangeDate,
        String contractRegistrationCategory,
        String collectionApplyDate,
        String lastPaymentMonth,
        String lastPayDate,
        String familyYn,
        String dateValue2,
        String registrar,
        String modifier,
        String remarks,
        LocalDateTime modifyDate,
        LocalDateTime systemDate,
        Long amount,
        String contractDetailStatus,
        String contract,
        String colUnnamed4,
        String insuredAlt,
        String insuredCategoryAlt,
        String insuredBirthDate,
        String insuredTelephoneAlt,
        String insuredZipCodeAlt,
        String insured2Alt,
        String insuredDetailAlt,
        String policyNumberAlt,
        String dBContractYn,
        String registerDate
) {
    public ContractMasterGa toEntity() {
        return ContractMasterGa.builder()
                .contractCode(contractCode)
                .recruitEmployeeCode(recruitEmployeeCode)
                .collectionEmployeeCode(collectionEmployeeCode)
                .contractType(contractType)
                .policyNumber(policyNumber)
                .partnerCompany(partnerCompany)
                .insuranceTypeCode(insuranceTypeCode)
                .insuranceTypeDetail(insuranceTypeDetail)
                .productCategory(productCategory)
                .insuranceProductCode(insuranceProductCode)
                .productCode(productCode)
                .productName(productName)
                .category(category)
                .contractStatus(contractStatus)
                .paidPremium(paidPremium)
                .convertedPremium(convertedPremium)
                .convertedPremium2(convertedPremium2)
                .convertedPremium3(convertedPremium3)
                .Rate(rate)
                .contractDate(contractDate)
                .DateValue(dateValue)
                .maturityDate(maturityDate)
                .insurance(insurance)
                .insuranceCategory(insuranceCategory)
                .colUnnamed(colUnnamed)
                .transferDate(transferDate)
                .collectionMethod(collectionMethod)
                .paymentMethod(paymentMethod)
                .colUnnamed2(colUnnamed2)
                .paymentCategory(paymentCategory)
                .paymentInstallment(paymentInstallment)
                .contractor(contractor)
                .contractorType(contractorType)
                .contractorResidentNumber(contractorResidentNumber)
                .contractorMobile(contractorMobile)
                .contractorPhone(contractorPhone)
                .contractorZipCode(contractorZipCode)
                .contractor2(contractor2)
                .contractorDetail(contractorDetail)
                .contractorZipCode2(contractorZipCode2)
                .contractor3(contractor3)
                .contractorTelephone(contractorTelephone)
                .contractorEmail(contractorEmail)
                .contractorMail(contractorMail)
                .insured(insured)
                .insuredCategory(insuredCategory)
                .insuredResidentNumber(insuredResidentNumber)
                .insuredMobile(insuredMobile)
                .insuredPhoneNumber(insuredPhoneNumber)
                .insuredZipCode(insuredZipCode)
                .insured2(insured2)
                .insuredDetail(insuredDetail)
                .insuredZipCode2(insuredZipCode2)
                .insured3(insured3)
                .insuredTelephone(insuredTelephone)
                .insuredEmail(insuredEmail)
                .insuredMail(insuredMail)
                .businessRegistrationNumber(businessRegistrationNumber)
                .vehicleNumber(vehicleNumber)
                .colUnnamed3(colUnnamed3)
                .Installment(installment)
                .statusChangeDate(statusChangeDate)
                .contractRegistrationCategory(contractRegistrationCategory)
                .collectionApplyDate(collectionApplyDate)
                .lastPaymentMonth(lastPaymentMonth)
                .lastPayDate(lastPayDate)
                .FamilyYn(familyYn)
                .DateValue2(dateValue2)
                .registrar(registrar)
                .modifier(modifier)
                .remarks(remarks)
                .modifyDate(modifyDate)
                .systemDate(systemDate)
                .Amount(amount)
                .contractDetailStatus(contractDetailStatus)
                .Contract(contract)
                .colUnnamed4(colUnnamed4)
                .insuredAlt(insuredAlt)
                .insuredCategoryAlt(insuredCategoryAlt)
                .InsuredBirthDate(insuredBirthDate)
                .insuredTelephoneAlt(insuredTelephoneAlt)
                .insuredZipCodeAlt(insuredZipCodeAlt)
                .insured2Alt(insured2Alt)
                .insuredDetailAlt(insuredDetailAlt)
                .policyNumberAlt(policyNumberAlt)
                .dBContractYn(dBContractYn)
                .RegisterDate(registerDate)
                .build();
    }
}
