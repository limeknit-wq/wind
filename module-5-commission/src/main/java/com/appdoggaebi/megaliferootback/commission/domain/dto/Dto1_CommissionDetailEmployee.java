package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class Dto1_CommissionDetailEmployee {

    private String performanceMonth;
    private String employeeCode;
    private String headquartersCode;
    private String branchCode;
    private String subBranchCode;
    private String centerCode;
    private String teamCode;
    private String commissionName;
    private String partnerCompany;
    private String policyNumber;
    private Integer installment;
    private String commissionType;
    private String paymentType;
    private String commissionAggregationType;
    private String collectionEmployeeCode;
    private String productCategory;
    private String paymentMethod;
    private String productName;
    private Long paidPremium;
    private Long convertedPremium;
    private BigDecimal paymentRate;
    private Long paymentAmount;
    private String previousPaymentDate;
    private String closingType;
    private String commissionTypeName;
    private String contractor;
    private String contractDate;
    private String productInsuranceType;
    private Long settlementMonthPremium;
    private String accumulationType;
    private String remarks;
    private String contractStatus;
    private BigDecimal basePaymentRate;
    private String excelRemarks;

    // 관리자 OV 필드 (FC행에 컬럼으로 합침 — MegaNet 방식)
    private String teamLeaderCode;
    private String teamLeaderName;
    private Long teamLeaderOvAmount;
    private BigDecimal teamLeaderOvRate;
    private BigDecimal teamLeaderBaseRate;
    private String centerLeaderCode;
    private String centerLeaderName;
    private Long centerLeaderOvAmount;
    private BigDecimal centerLeaderBaseRate;
    private String branchLeaderCode;
    private String branchLeaderName;
    private Long branchLeaderOvAmount;
    private BigDecimal branchLeaderOvRate;
    private BigDecimal branchLeaderBaseRate;
    private String divisionLeaderCode;
    private String divisionLeaderName;
    private Long divisionLeaderOvAmount;
    private BigDecimal divisionLeaderOvRate;
    private String headquartersLeaderCode;
    private String headquartersLeaderName;
    private Long headquartersLeaderOvAmount;
    private BigDecimal headquartersLeaderOvRate;
    private BigDecimal headquartersLeaderBaseRate;
    private String recruiterCode;
    private String recruiterName;
    private Long recruiterOvAmount;
    private BigDecimal recruiterOvRate;

    // enrichment
    private String employeeName;
    private String positionName;
    private String employmentStatus;
    private String headquartersName;
    private String branchName;
    private String subBranchName;
    private String centerName;
    private String teamName;
    private String shareRate;

    public Dto1_CommissionDetailEmployee(CommissionDetailEmployee entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.employeeCode = entity.getEmployeeCode();
        this.headquartersCode = entity.getHeadquartersCode();
        this.branchCode = entity.getBranchCode();
        this.subBranchCode = entity.getSubBranchCode();
        this.centerCode = entity.getCenterCode();
        this.teamCode = entity.getTeamCode();
        this.commissionName = entity.getCommissionName();
        this.partnerCompany = entity.getPartnerCompany();
        this.policyNumber = entity.getPolicyNumber();
        this.installment = entity.getInstallment();
        this.commissionType = entity.getCommissionType();
        this.paymentType = entity.getPaymentType();
        this.commissionAggregationType = entity.getCommissionAggregationType();
        this.collectionEmployeeCode = entity.getCollectionEmployeeCode();
        this.productCategory = entity.getProductCategory();
        this.paymentMethod = entity.getPaymentMethod();
        this.productName = entity.getProductName();
        this.paidPremium = entity.getPaidPremium();
        this.convertedPremium = entity.getConvertedPremium();
        this.paymentRate = entity.getPaymentRate();
        this.paymentAmount = entity.getPaymentAmount();
        this.previousPaymentDate = entity.getPreviousPaymentDate();
        this.closingType = entity.getClosingType();
        this.commissionTypeName = entity.getCommissionTypeName();
        this.contractor = entity.getContractor();
        this.contractDate = entity.getContractDate();
        this.productInsuranceType = entity.getProductInsuranceType();
        this.settlementMonthPremium = entity.getSettlementMonthPremium();
        this.accumulationType = entity.getAccumulationType();
        this.remarks = entity.getRemarks();
        this.contractStatus = entity.getContractStatus();
        this.basePaymentRate = entity.getBasePaymentRate();
        this.excelRemarks = entity.getExcelRemarks();
    }
}
