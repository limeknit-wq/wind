package com.appdoggaebi.megaliferootback.auto.domain.dto;

import lombok.Data;

/**
 * 자동차 계약 목록 조회용 DTO
 */
@Data
public class DtoAutoContractView {

    // ── 자동차_계약마스터 주요 필드 ──
    private Long contractNumber;
    private String contractDate;
    private String vehicleNumber;
    private String insuranceCompanyCode;
    private String policyNumber;
    private String insurance;
    private String insuranceStartDate;
    private String insuranceEndDate;
    private String insuredNumber;
    private String insuredName;
    private String collectionEmployeeCode;
    private String designEmployeeCode;
    private String contractStatus;
    private String previousInsuranceCompany;
    private Long premium;
    private Long firstPremium;
    private Long finalPremium;
    private String paymentMethod;
    private Integer paymentInstallment;
    private String objectCategory;
    private String acquisitionCategory;
    private String insuranceType;
    private String productName;
    private String vehicleCategory;
    private String vehicleName;
    private String modelYear;
    private String cc;
    private String tonPassengerCount;
    private String transferCategory;
    private String contractorName;
    private String etcMatter;
    private String grade;
    private Long vehicleValue;

    // ── 계약자 상세 필드 ──
    private String contractorResidentNumber;
    private String contractorHP;
    private String contractorTEL;
    private String contractor2;           // 계약자 전자주소(이메일)
    private String contractorBankCode;
    private String contractorAccountNumber;
    private String virtualAccountBankCode;
    private String virtualAccountNumber;
    private String contractorZipCode;
    private String contractor3;           // 계약자 주소
    private String contractorDetail;      // 계약자 상세주소

    // ── 피보험자 상세 필드 ──
    private String insuredHP;
    private String insuredTEL;
    private String insured;               // 피보험자 전자주소(이메일)
    private String insuredZipCode;
    private String insured2;              // 피보험자 주소
    private String insuredDetail;         // 피보험자 상세주소

    // ── 차량 상세 필드 ──
    private String vehicleCode;
    private String vehicleSpecialRate;
    private Long accessoryValue;
    private Long vehicleTotal;
    private Long partialValue;
    private String vehicleModelCode;
    private String vehicleQuarter;

    // ── 담보 상세 필드 ──
    private String ageLimit;
    private String driverLimit;
    private String personalInjury2;
    private String propertyDamage;
    private String ownInjury;
    private String uninsured;
    private String ownVehicle;
    private String propertySurcharge;
    private String handwrittenSignatureDate;
    private String mileageApplyYn;
    private String mileageDiscount;
    private String annualMileage;

    // ── JOIN / enrichment 필드 ──
    private String category;             // 구분 (MegaNet 계산: 신계약/이전)
    private String insuranceCompanyName;
    private String insuranceTypeName;    // 보험종목명
    private String collectionEmployeeName;
    private String collectionStoreCode;
    private String collectionStoreName;
    private String designEmployeeName;
    private String designStoreCode;
    private String designStoreName;
    private String businessUnitName;
    private String headquartersName;
    private String branchName;
    private String centerName;
    private String teamName;

    /**
     * 엔티티에서 DtoAutoContractView 생성 (JOIN 필드는 이후 enrichment에서 설정)
     */
    public static DtoAutoContractView fromEntity(com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster e) {
        DtoAutoContractView dto = new DtoAutoContractView();
        dto.contractNumber = e.getContractNumber();
        dto.contractDate = e.getContractDate();
        dto.vehicleNumber = e.getVehicleNumber();
        dto.insuranceCompanyCode = e.getInsuranceCompanyCode();
        dto.policyNumber = e.getPolicyNumber();
        dto.insurance = e.getInsurance();
        dto.insuranceStartDate = e.getInsuranceStartDate();
        dto.insuranceEndDate = e.getInsuranceEndDate();
        dto.insuredNumber = e.getInsuredNumber();
        dto.insuredName = e.getInsuredName();
        dto.collectionEmployeeCode = e.getCollectionEmployeeCode();
        dto.designEmployeeCode = e.getDesignEmployeeCode();
        dto.contractStatus = e.getContractStatus();
        dto.previousInsuranceCompany = e.getPreviousInsuranceCompany();
        dto.premium = e.getPremium();
        dto.firstPremium = e.getFirstPremium();
        dto.finalPremium = e.getFinalPremium();
        dto.paymentMethod = e.getPaymentMethod();
        dto.paymentInstallment = e.getPaymentInstallment();
        dto.objectCategory = e.getObjectCategory();
        dto.acquisitionCategory = e.getAcquisitionCategory();
        dto.insuranceType = e.getInsuranceType();
        dto.productName = e.getProductName();
        dto.vehicleCategory = e.getVehicleCategory();
        dto.vehicleName = e.getVehicleName();
        dto.modelYear = e.getModelYear();
        dto.cc = e.getCc();
        dto.tonPassengerCount = e.getTonPassengerCount();
        dto.transferCategory = e.getTransferCategory();
        dto.contractorName = e.getContractorName();
        dto.etcMatter = e.getEtcMatter();
        dto.grade = e.getGrade();
        dto.vehicleValue = e.getVehicleValue();
        // 계약자 상세
        dto.contractorResidentNumber = e.getContractorResidentNumber();
        dto.contractorHP = e.getContractorHP();
        dto.contractorTEL = e.getContractorTEL();
        dto.contractor2 = e.getContractor2();
        dto.contractorBankCode = e.getContractorBankCode();
        dto.contractorAccountNumber = e.getContractorAccountNumber();
        dto.virtualAccountBankCode = e.getVirtualAccountBankCode();
        dto.virtualAccountNumber = e.getVirtualAccountNumber();
        dto.contractorZipCode = e.getContractorZipCode();
        dto.contractor3 = e.getContractor3();
        dto.contractorDetail = e.getContractorDetail();
        // 피보험자 상세
        dto.insuredHP = e.getInsuredHP();
        dto.insuredTEL = e.getInsuredTEL();
        dto.insured = e.getInsured();
        dto.insuredZipCode = e.getInsuredZipCode();
        dto.insured2 = e.getInsured2();
        dto.insuredDetail = e.getInsuredDetail();
        // 차량 상세
        dto.vehicleCode = e.getVehicleCode();
        dto.vehicleSpecialRate = e.getVehicleSpecialRate();
        dto.accessoryValue = e.getAccessoryValue();
        dto.vehicleTotal = e.getVehicleTotal();
        dto.partialValue = e.getPartialValue();
        dto.vehicleModelCode = e.getVehicleModelCode();
        dto.vehicleQuarter = e.getVehicleQuarter();
        // 담보 상세
        dto.ageLimit = e.getAgeLimit();
        dto.driverLimit = e.getDriverLimit();
        dto.personalInjury2 = e.getPersonalInjury2();
        dto.propertyDamage = e.getPropertyDamage();
        dto.ownInjury = e.getOwnInjury();
        dto.uninsured = e.getUninsured();
        dto.ownVehicle = e.getOwnVehicle();
        dto.propertySurcharge = e.getPropertySurcharge();
        dto.handwrittenSignatureDate = e.getHandwrittenSignatureDate();
        dto.mileageApplyYn = e.getMileageApplyYn();
        dto.mileageDiscount = e.getMileageDiscount();
        dto.annualMileage = e.getAnnualMileage();
        return dto;
    }

    /**
     * Native query 결과에서 DtoAutoContractView 생성
     */
    public static DtoAutoContractView fromNativeQuery(Object[] row) {
        DtoAutoContractView dto = new DtoAutoContractView();
        int i = 0;
        dto.contractNumber = row[i] != null ? ((Number) row[i]).longValue() : null; i++;
        dto.contractDate = str(row[i]); i++;
        dto.vehicleNumber = str(row[i]); i++;
        dto.insuranceCompanyCode = str(row[i]); i++;
        dto.policyNumber = str(row[i]); i++;
        dto.insurance = str(row[i]); i++;
        dto.insuranceStartDate = str(row[i]); i++;
        dto.insuranceEndDate = str(row[i]); i++;
        dto.insuredNumber = str(row[i]); i++;
        dto.insuredName = str(row[i]); i++;
        dto.collectionEmployeeCode = str(row[i]); i++;
        dto.designEmployeeCode = str(row[i]); i++;
        dto.contractStatus = str(row[i]); i++;
        dto.previousInsuranceCompany = str(row[i]); i++;
        dto.premium = row[i] != null ? ((Number) row[i]).longValue() : null; i++;
        dto.firstPremium = row[i] != null ? ((Number) row[i]).longValue() : null; i++;
        dto.finalPremium = row[i] != null ? ((Number) row[i]).longValue() : null; i++;
        dto.paymentMethod = str(row[i]); i++;
        dto.paymentInstallment = row[i] != null ? ((Number) row[i]).intValue() : null; i++;
        dto.objectCategory = str(row[i]); i++;
        dto.acquisitionCategory = str(row[i]); i++;
        dto.insuranceType = str(row[i]); i++;
        dto.productName = str(row[i]); i++;
        dto.vehicleCategory = str(row[i]); i++;
        dto.vehicleName = str(row[i]); i++;
        dto.modelYear = str(row[i]); i++;
        dto.cc = str(row[i]); i++;
        dto.tonPassengerCount = str(row[i]); i++;
        dto.transferCategory = str(row[i]); i++;
        dto.contractorName = str(row[i]); i++;
        dto.etcMatter = str(row[i]); i++;
        dto.grade = str(row[i]); i++;
        dto.vehicleValue = row[i] != null ? ((Number) row[i]).longValue() : null; i++;
        // JOIN 필드
        dto.collectionEmployeeName = trimStr(row[i]); i++;
        dto.collectionStoreCode = trimStr(row[i]); i++;
        dto.collectionStoreName = trimStr(row[i]); i++;
        dto.designEmployeeName = trimStr(row[i]); i++;
        dto.designStoreCode = trimStr(row[i]); i++;
        dto.designStoreName = trimStr(row[i]); i++;
        return dto;
    }

    private static String str(Object obj) {
        return obj != null ? obj.toString() : null;
    }

    private static String trimStr(Object obj) {
        return obj != null ? obj.toString().trim() : null;
    }
}
