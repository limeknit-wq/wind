package com.appdoggaebi.megaliferootback.contract.controller.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import jakarta.validation.constraints.NotBlank;

import java.time.LocalDateTime;

public record ContractRegisterRequest(
        @NotBlank String insuranceCompanyCode,
        @NotBlank String policyNumber,
        String groupPolicyNumber,
        String vehicleNumber,
        String contractDate,
        String modifiedContractDate,
        String insuranceStartDate,
        String insuranceEndDate,
        String contractType,
        String insuranceTypeCode,
        String insuranceTypeDetail,
        String productGroup,
        String insuranceProductCode,
        String productCode,
        String productName,
        String paymentCycle,
        String collectionMethod,
        String paymentDueCode,
        String paymentPeriodType,
        String paymentDueName,
        String insurancePeriod,
        String insurancePeriodType,
        Integer pensionStartAge,
        String maturityDate,
        String maturityDate2,
        String expiryDate,
        Integer upcomingInstallment,
        Long lastPaymentInstallment,
        String lastPaymentDate,
        String lastPaymentMonth,
        String status,
        String contractStatus,
        String contractStatusInsurer,
        String contractStatusBranch,
        String contractDetailStatus,
        String returnReason,
        Long insuranceAmount,
        Long firstPremium,
        Long originalPremium,
        Long actualPremium,
        Long monthlyPremium,
        Long monthlyConvertedPremium,
        Long insurerConvertedP1stYear,
        Long insurerConvertedP2ndYear,
        Long insurerConvertedP3rdYear,
        Long convertedP1stYear,
        Long convertedP2ndYear,
        Long convertedP3rdYear,
        Long mc1stYear,
        Long mc2ndYear,
        Long mc3rdYear,
        Long totalConvertedPremium,
        String recruitAgentCode,
        String recruitEmployeeCode,
        String managerAgentCode,
        String managerEmployeeCode,
        String collectionAgentCode,
        String collectionEmployeeCode,
        Long contractorCustomerNumber,
        String contractorType,
        String contractorName,
        String contractorCeoName,
        String contractorResidentNumber,
        String contractorForeignerType,
        String contractorPhone,
        String contractorPhone2,
        String contractorPhone3,
        String contractorMobile,
        String contractorMobile2,
        String contractorMobile3,
        String contractorEmail,
        String contractorZipCode,
        String contractorAddress1,
        String contractorAddress2,
        String contractorJob,
        Long insuredCustomerNumber,
        String insuredType,
        String insuredName,
        String insuredCeoName,
        String insuredResidentNumber,
        String insuredForeignerType,
        String insuredPhone,
        String insuredPhone2,
        String insuredPhone3,
        String insuredMobile,
        String insuredMobile2,
        String insuredMobile3,
        String insuredEmail,
        String insuredZipCode,
        String insuredAddress,
        String insuredDetailAddress,
        String insuredJob,
        String contractorRelation,
        String desiredTransferDate,
        String transferDate,
        String bankName,
        String accountNumber,
        String accountHolder,
        String accountHolderResidentNumber,
        String virtualAccount,
        String contractTransferType,
        String endorsementType,
        String receiptStatus,
        Double adjustmentRate,
        Double productConversionRate,
        String nextMonthCommissionApplyYn,
        String prepaymentYn,
        Integer prepaymentMonths,
        String contractConcept,
        Integer closingId,
        Integer selfContractInfo,
        Integer highValueContractYn,
        String renewalYn,
        String mobileContractYn,
        Long privacyConsentId,
        String remarks,
        Integer contractId,
        String registerEmployeeCode,
        LocalDateTime registerDate,
        String modifyEmployeeCode,
        LocalDateTime modifyDate,
        String insurerCollectionAgentCode,
        String insurerCollectionEmployeeCode,
        String statusChangeDate,
        String transferOutDate,
        String transferInDate
) {
    public ContractMaster toEntity() {
        return ContractMaster.builder()
                .insuranceCompanyCode(insuranceCompanyCode)
                .policyNumber(policyNumber)
                .groupPolicyNumber(groupPolicyNumber)
                .vehicleNumber(vehicleNumber)
                .contractDate(contractDate)
                .modifiedContractDate(modifiedContractDate)
                .insuranceStartDate(insuranceStartDate)
                .insuranceEndDate(insuranceEndDate)
                .contractType(contractType)
                .insuranceTypeCode(insuranceTypeCode)
                .insuranceTypeDetail(insuranceTypeDetail)
                .productGroup(productGroup)
                .insuranceProductCode(insuranceProductCode)
                .productCode(productCode)
                .productName(productName)
                .paymentCycle(paymentCycle)
                .collectionMethod(collectionMethod)
                .paymentDueCode(paymentDueCode)
                .paymentPeriodType(paymentPeriodType)
                .paymentDueName(paymentDueName)
                .insurancePeriod(insurancePeriod)
                .insurancePeriodType(insurancePeriodType)
                .pensionStartAge(pensionStartAge)
                .maturityDate(maturityDate)
                .maturityDate2(maturityDate2)
                .expiryDate(expiryDate)
                .upcomingInstallment(upcomingInstallment)
                .lastPaymentInstallment(lastPaymentInstallment)
                .lastPaymentDate(lastPaymentDate)
                .lastPaymentMonth(lastPaymentMonth)
                .Status(status)
                .contractStatus(contractStatus)
                .contractStatusInsurer(contractStatusInsurer)
                .contractStatusBranch(contractStatusBranch)
                .contractDetailStatus(contractDetailStatus)
                .returnReason(returnReason)
                .insuranceAmount(insuranceAmount)
                .firstPremium(firstPremium)
                .originalPremium(originalPremium)
                .actualPremium(actualPremium)
                .monthlyPremium(monthlyPremium)
                .monthlyConvertedPremium(monthlyConvertedPremium)
                .insurerConvertedP1stYear(insurerConvertedP1stYear)
                .insurerConvertedP2ndYear(insurerConvertedP2ndYear)
                .insurerConvertedP3rdYear(insurerConvertedP3rdYear)
                .convertedP1stYear(convertedP1stYear)
                .convertedP2ndYear(convertedP2ndYear)
                .convertedP3rdYear(convertedP3rdYear)
                .mc1stYear(mc1stYear)
                .mc2ndYear(mc2ndYear)
                .mc3rdYear(mc3rdYear)
                .totalConvertedPremium(totalConvertedPremium)
                .recruitAgentCode(recruitAgentCode)
                .recruitEmployeeCode(recruitEmployeeCode)
                .managerAgentCode(managerAgentCode)
                .managerEmployeeCode(managerEmployeeCode)
                .collectionAgentCode(collectionAgentCode)
                .collectionEmployeeCode(collectionEmployeeCode)
                .contractorCustomerNumber(contractorCustomerNumber)
                .contractorType(contractorType)
                .contractorName(contractorName)
                .contractorCeoName(contractorCeoName)
                .contractorResidentNumber(contractorResidentNumber)
                .contractorForeignerType(contractorForeignerType)
                .contractorPhone(contractorPhone)
                .contractorPhone2(contractorPhone2)
                .contractorPhone3(contractorPhone3)
                .contractorMobile(contractorMobile)
                .contractorMobile2(contractorMobile2)
                .contractorMobile3(contractorMobile3)
                .contractorEmail(contractorEmail)
                .contractorZipCode(contractorZipCode)
                .contractorAddress1(contractorAddress1)
                .contractorAddress2(contractorAddress2)
                .contractorJob(contractorJob)
                .insuredCustomerNumber(insuredCustomerNumber)
                .insuredType(insuredType)
                .insuredName(insuredName)
                .insuredCeoName(insuredCeoName)
                .insuredResidentNumber(insuredResidentNumber)
                .insuredForeignerType(insuredForeignerType)
                .insuredPhone(insuredPhone)
                .insuredPhone2(insuredPhone2)
                .insuredPhone3(insuredPhone3)
                .insuredMobile(insuredMobile)
                .insuredMobile2(insuredMobile2)
                .insuredMobile3(insuredMobile3)
                .insuredEmail(insuredEmail)
                .insuredZipCode(insuredZipCode)
                .insuredAddress(insuredAddress)
                .insuredDetailAddress(insuredDetailAddress)
                .insuredJob(insuredJob)
                .contractorRelation(contractorRelation)
                .desiredTransferDate(desiredTransferDate)
                .transferDate(transferDate)
                .bankName(bankName)
                .accountNumber(accountNumber)
                .accountHolder(accountHolder)
                .accountHolderResidentNumber(accountHolderResidentNumber)
                .virtualAccount(virtualAccount)
                .contractTransferType(contractTransferType)
                .endorsementType(endorsementType)
                .receiptStatus(receiptStatus)
                .adjustmentRate(adjustmentRate)
                .productConversionRate(productConversionRate)
                .nextMonthCommissionApplyYn(nextMonthCommissionApplyYn)
                .prepaymentYn(prepaymentYn)
                .prepaymentMonths(prepaymentMonths)
                .contractConcept(contractConcept)
                .closingId(closingId)
                .selfContractInfo(selfContractInfo)
                .highValueContractYn(highValueContractYn)
                .renewalYn(renewalYn)
                .mobileContractYn(mobileContractYn)
                .privacyConsentId(privacyConsentId)
                .remarks(remarks)
                .contractId(contractId)
                .registerEmployeeCode(registerEmployeeCode)
                .registerDate(registerDate)
                .modifyEmployeeCode(modifyEmployeeCode)
                .modifyDate(modifyDate)
                .insurerCollectionAgentCode(insurerCollectionAgentCode)
                .insurerCollectionEmployeeCode(insurerCollectionEmployeeCode)
                .statusChangeDate(statusChangeDate)
                .transferOutDate(transferOutDate)
                .transferInDate(transferInDate)
                .build();
    }
}
