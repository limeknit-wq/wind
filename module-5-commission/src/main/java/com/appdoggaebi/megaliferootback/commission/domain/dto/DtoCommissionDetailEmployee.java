package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class DtoCommissionDetailEmployee {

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

    public DtoCommissionDetailEmployee(CommissionDetailEmployee entity) {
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
