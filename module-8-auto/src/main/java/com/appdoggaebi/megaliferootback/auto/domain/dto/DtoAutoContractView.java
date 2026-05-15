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

    // ── JOIN / enrichment 필드 ──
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
