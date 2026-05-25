package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class Dto1_CommissionDetailEmployee {

    private String performanceMonth;         // CommissionDetailEmployee.performanceMonth
    private String employeeCode;             // CommissionDetailEmployee.employeeCode
    private String headquartersCode;         // CommissionDetailEmployee.headquartersCode
    private String branchCode;               // CommissionDetailEmployee.branchCode
    private String subBranchCode;            // CommissionDetailEmployee.subBranchCode
    private String centerCode;               // CommissionDetailEmployee.centerCode
    private String teamCode;                 // CommissionDetailEmployee.teamCode
    private String commissionName;           // CommissionDetailEmployee.commissionName
    private String partnerCompany;           // CommissionDetailEmployee.partnerCompany
    private String policyNumber;             // CommissionDetailEmployee.policyNumber
    private Integer installment;             // CommissionDetailEmployee.installment
    private String commissionType;           // CommissionDetailEmployee.commissionType
    private String paymentType;              // CommissionDetailEmployee.paymentType
    private String commissionAggregationType; // CommissionDetailEmployee.commissionAggregationType
    private String collectionEmployeeCode;   // CommissionDetailEmployee.collectionEmployeeCode
    private String productCategory;          // CommissionDetailEmployee.productCategory
    private String paymentMethod;            // CommissionDetailEmployee.paymentMethod
    private String productName;              // CommissionDetailEmployee.productName
    private Long paidPremium;                // CommissionDetailEmployee.paidPremium
    private Long convertedPremium;           // CommissionDetailEmployee.convertedPremium
    private BigDecimal paymentRate;          // CommissionDetailEmployee.paymentRate
    private Long paymentAmount;              // CommissionDetailEmployee.paymentAmount
    private String previousPaymentDate;      // CommissionDetailEmployee.previousPaymentDate
    private String closingType;              // CommissionDetailEmployee.closingType
    private String commissionTypeName;       // CommissionDetailEmployee.commissionTypeName
    private String contractor;               // CommissionDetailEmployee.contractor
    private String contractDate;             // CommissionDetailEmployee.contractDate
    private String productInsuranceType;     // CommissionDetailEmployee.productInsuranceType
    private Long settlementMonthPremium;     // CommissionDetailEmployee.settlementMonthPremium
    private String accumulationType;         // CommissionDetailEmployee.accumulationType
    private String remarks;                  // CommissionDetailEmployee.remarks
    private String contractStatus;           // CommissionDetailEmployee.contractStatus
    private BigDecimal basePaymentRate;      // CommissionDetailEmployee.basePaymentRate
    private String excelRemarks;             // CommissionDetailEmployee.excelRemarks

    // 관리자 OV 필드 (FC행에 컬럼으로 합침 — MegaNet 방식)
    // CommissionPaymentService.mergeManagerOvIntoFcRows()에서 관리자행(수수료구분='관리자')의 값을 FC행에 병합
    private String teamLeaderCode;           // 관리자행(수수료명 contains '팀장').employeeCode
    private String teamLeaderName;           // (미사용)
    private Long teamLeaderOvAmount;         // 관리자행(수수료명 contains '팀장').paymentAmount (지급액)
    private BigDecimal teamLeaderOvRate;     // 관리자행(수수료명 contains '팀장').paymentRate (지급율)
    private BigDecimal teamLeaderBaseRate;   // 관리자행(수수료명 contains '팀장').basePaymentRate (기본지급율)
    private String centerLeaderCode;         // 관리자행(수수료명 contains '센터장').employeeCode
    private String centerLeaderName;         // (미사용)
    private Long centerLeaderOvAmount;       // 관리자행(수수료명 contains '센터장').paymentAmount (지급액)
    private BigDecimal centerLeaderBaseRate; // 관리자행(수수료명 contains '센터장').basePaymentRate (기본지급율)
    private String branchLeaderCode;         // 관리자행(수수료명 contains '지점장').employeeCode
    private String branchLeaderName;         // (미사용)
    private Long branchLeaderOvAmount;       // 관리자행(수수료명 contains '지점장').paymentAmount (지급액)
    private BigDecimal branchLeaderOvRate;   // 관리자행(수수료명 contains '지점장').paymentRate (지급율)
    private BigDecimal branchLeaderBaseRate; // 관리자행(수수료명 contains '지점장').basePaymentRate (기본지급율)
    private String divisionLeaderCode;       // SP 지사장OV: 지사장코드
    private String divisionLeaderName;       // SP 지사장OV: 지사장명
    private Long divisionLeaderOvAmount;     // SP 지사장OV: 지사장지급액
    private BigDecimal divisionLeaderOvRate; // SP 지사장OV: 지사장지급율
    private BigDecimal divisionLeaderBaseRate; // SP 지사장OV: 지사장규정지급율
    private String headquartersLeaderCode;   // SP 본부장OV: 본부장코드
    private String headquartersLeaderName;   // SP 본부장OV: 본부장명
    private Long headquartersLeaderOvAmount; // SP 본부장OV: 본부장지급액
    private BigDecimal headquartersLeaderOvRate; // SP 본부장OV: 본부장지급율
    private BigDecimal headquartersLeaderBaseRate; // SP 본부장OV: 본부장규정지급율
    private String recruiterCode;            // SP 유치자OV: 유치자코드
    private String recruiterName;            // SP 유치자OV: 유치자명
    private Long recruiterOvAmount;          // SP 유치자OV: 유치자지급액
    private BigDecimal recruiterOvRate;      // SP 유치자OV: 유치자지급율
    private BigDecimal recruiterBaseRate;    // SP 유치자OV: 유치자규정지급율
    private BigDecimal centerLeaderOvRate;   // SP 센터장OV: 센터장지급율

    // 모집사원 enrichment (SyClosingEmployeeMaster 기반)
    private String employeeName;             // 사원명 | SyClosingEmployeeMaster.employeeName
    private String positionName;             // 직급 | SyClosingEmployeeMaster.positionGradeName
    private String employmentStatus;         // 재직구분 | SyClosingEmployeeMaster.resignedYn → 재직/퇴직
    private String headquartersName;         // 사업단명 | SyClosingEmployeeMaster.businessUnitName
    private String branchName;               // 본부명 | SyClosingEmployeeMaster.headquartersName
    private String subBranchName;            // 지점명 | SyClosingEmployeeMaster.subBranchName
    private String centerName;               // 센터(팀)명 | SyClosingEmployeeMaster.name
    private String teamName;                 // 팀명 | SyClosingEmployeeMaster.teamName
    private String shareRate;                // 공유율 | CommissionShareHolder.shareRate

    // 수금사원 enrichment (SyClosingEmployeeMaster 기반)
    private String collectionEmployeeName;   // 수금사원명
    private String collectionHeadquartersName; // 수금사업단명
    private String collectionBranchName;     // 수금본부명
    private String collectionSubBranchName;  // 수금지점명
    private String collectionCenterName;     // 수금센터(팀)명
    private String collectionTeamName;       // 수금팀명

    // 보험사구분 (제휴사코드 기반 파생)
    private String insurerType;              // 생보/손보 (partnerCompany 접두사 ISR1=생보, ISR2=손보)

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
