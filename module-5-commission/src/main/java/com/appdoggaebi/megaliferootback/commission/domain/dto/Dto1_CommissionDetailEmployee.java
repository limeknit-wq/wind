package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import lombok.Data;

import java.math.BigDecimal;

@Data
public class Dto1_CommissionDetailEmployee {

    private String performanceMonth;         // ← CommissionDetailEmployee.performanceMonth (수수료상세_사원.업적년월)
    private String employeeCode;             // ← CommissionDetailEmployee.employeeCode (수수료상세_사원.사원코드)
    private String headquartersCode;         // ← CommissionDetailEmployee.headquartersCode (수수료상세_사원.본부코드)
    private String branchCode;               // ← CommissionDetailEmployee.branchCode (수수료상세_사원.지사코드)
    private String subBranchCode;            // ← CommissionDetailEmployee.subBranchCode (수수료상세_사원.지점코드)
    private String centerCode;               // ← CommissionDetailEmployee.centerCode (수수료상세_사원.센터코드)
    private String teamCode;                 // ← CommissionDetailEmployee.teamCode (수수료상세_사원.팀코드)
    private String commissionName;           // ← CommissionDetailEmployee.commissionName (수수료상세_사원.수수료명)
    private String partnerCompany;           // ← CommissionDetailEmployee.partnerCompany (수수료상세_사원.제휴사)
    private String policyNumber;             // ← CommissionDetailEmployee.policyNumber (수수료상세_사원.증권번호)
    private Integer installment;             // ← CommissionDetailEmployee.installment (수수료상세_사원.회차)
    private String commissionType;           // ← CommissionDetailEmployee.commissionType (수수료상세_사원.수수료구분)
    private String paymentType;              // ← CommissionDetailEmployee.paymentType (수수료상세_사원.지급구분)
    private String commissionAggregationType; // ← CommissionDetailEmployee.commissionAggregationType (수수료상세_사원.수수료집계구분)
    private String collectionEmployeeCode;   // ← CommissionDetailEmployee.collectionEmployeeCode (수수료상세_사원.수금사원코드)
    private String productCategory;          // ← CommissionDetailEmployee.productCategory (수수료상세_사원.상품종류)
    private String paymentMethod;            // ← CommissionDetailEmployee.paymentMethod (수수료상세_사원.납입방법)
    private String productName;              // ← CommissionDetailEmployee.productName (수수료상세_사원.상품명)
    private Long paidPremium;                // ← CommissionDetailEmployee.paidPremium (수수료상세_사원.납입보험료)
    private Long convertedPremium;           // ← CommissionDetailEmployee.convertedPremium (수수료상세_사원.환산보험료)
    private BigDecimal paymentRate;          // ← CommissionDetailEmployee.paymentRate (수수료상세_사원.지급율)
    private Long paymentAmount;              // ← CommissionDetailEmployee.paymentAmount (수수료상세_사원.지급액)
    private String previousPaymentDate;      // ← CommissionDetailEmployee.previousPaymentDate (수수료상세_사원.기지급일)
    private String closingType;              // ← CommissionDetailEmployee.closingType (수수료상세_사원.마감구분)
    private String commissionTypeName;       // ← CommissionDetailEmployee.commissionTypeName (수수료상세_사원.수수료구분명)
    private String contractor;               // ← CommissionDetailEmployee.contractor (수수료상세_사원.계약자)
    private String contractDate;             // ← CommissionDetailEmployee.contractDate (수수료상세_사원.계약일자)
    private String productInsuranceType;     // ← CommissionDetailEmployee.productInsuranceType (수수료상세_사원.상품보종)
    private Long settlementMonthPremium;     // ← CommissionDetailEmployee.settlementMonthPremium (수수료상세_사원.정산월초)
    private String accumulationType;         // ← CommissionDetailEmployee.accumulationType (수수료상세_사원.적립구분)
    private String remarks;                  // ← CommissionDetailEmployee.remarks (수수료상세_사원.비고)
    private String contractStatus;           // ← CommissionDetailEmployee.contractStatus (수수료상세_사원.계약상태)
    private BigDecimal basePaymentRate;      // ← CommissionDetailEmployee.basePaymentRate (수수료상세_사원.기본지급율)
    private String excelRemarks;             // ← CommissionDetailEmployee.excelRemarks (수수료상세_사원.엑셀비고)

    // 관리자 OV 필드 (FC행에 컬럼으로 합침 — MegaNet 방식)
    // CommissionPaymentService.mergeManagerOvIntoFcRows()에서 관리자행(수수료구분='관리자')의 값을 FC행에 병합
    private String teamLeaderCode;           // ← [OV merge] 관리자행(수수료명 contains '팀장').employeeCode
    private String teamLeaderName;           // ← [미사용] 항상 null — mergeManagerOvIntoFcRows에서 미설정
    private Long teamLeaderOvAmount;         // ← [OV merge] 관리자행(수수료명 contains '팀장').paymentAmount (지급액)
    private BigDecimal teamLeaderOvRate;     // ← [OV merge] 관리자행(수수료명 contains '팀장').paymentRate (지급율)
    private BigDecimal teamLeaderBaseRate;   // ← [OV merge] 관리자행(수수료명 contains '팀장').basePaymentRate (기본지급율)
    private String centerLeaderCode;         // ← [OV merge] 관리자행(수수료명 contains '센터장').employeeCode
    private String centerLeaderName;         // ← [미사용] 항상 null — mergeManagerOvIntoFcRows에서 미설정
    private Long centerLeaderOvAmount;       // ← [OV merge] 관리자행(수수료명 contains '센터장').paymentAmount (지급액)
    private BigDecimal centerLeaderBaseRate; // ← [OV merge] 관리자행(수수료명 contains '센터장').basePaymentRate (기본지급율)
    private String branchLeaderCode;         // ← [OV merge] 관리자행(수수료명 contains '지점장').employeeCode
    private String branchLeaderName;         // ← [미사용] 항상 null — mergeManagerOvIntoFcRows에서 미설정
    private Long branchLeaderOvAmount;       // ← [OV merge] 관리자행(수수료명 contains '지점장').paymentAmount (지급액)
    private BigDecimal branchLeaderOvRate;   // ← [OV merge] 관리자행(수수료명 contains '지점장').paymentRate (지급율)
    private BigDecimal branchLeaderBaseRate; // ← [OV merge] 관리자행(수수료명 contains '지점장').basePaymentRate (기본지급율)
    private String divisionLeaderCode;       // ← [미사용] 항상 null — mergeManagerOvIntoFcRows에서 미설정
    private String divisionLeaderName;       // ← [미사용] 항상 null — mergeManagerOvIntoFcRows에서 미설정
    private Long divisionLeaderOvAmount;     // ← [미사용] 항상 null — mergeManagerOvIntoFcRows에서 미설정
    private BigDecimal divisionLeaderOvRate; // ← [미사용] 항상 null — mergeManagerOvIntoFcRows에서 미설정
    private String headquartersLeaderCode;   // ← [OV merge] 관리자행(수수료명 contains '본부장').employeeCode
    private String headquartersLeaderName;   // ← [미사용] 항상 null — mergeManagerOvIntoFcRows에서 미설정
    private Long headquartersLeaderOvAmount; // ← [OV merge] 관리자행(수수료명 contains '본부장').paymentAmount (지급액)
    private BigDecimal headquartersLeaderOvRate; // ← [OV merge] 관리자행(수수료명 contains '본부장').paymentRate (지급율)
    private BigDecimal headquartersLeaderBaseRate; // ← [OV merge] 관리자행(수수료명 contains '본부장').basePaymentRate (기본지급율)
    private String recruiterCode;            // ← [OV merge] 관리자행(수수료명 contains '유치').employeeCode
    private String recruiterName;            // ← [미사용] 항상 null — mergeManagerOvIntoFcRows에서 미설정
    private Long recruiterOvAmount;          // ← [OV merge] 관리자행(수수료명 contains '유치').paymentAmount (지급액)
    private BigDecimal recruiterOvRate;      // ← [OV merge] 관리자행(수수료명 contains '유치').paymentRate (지급율)

    // enrichment — CommissionPaymentService.enrichDetailEmployeeNames()에서 SyClosingEmployeeMaster 기반 설정
    private String employeeName;             // ← [enrichment] SyClosingEmployeeMaster.employeeName (마감사원마스터.사원명)
    private String positionName;             // ← [enrichment] SyClosingEmployeeMaster.positionGradeName (마감사원마스터.직급명)
    private String employmentStatus;         // ← [enrichment] SyClosingEmployeeMaster.resignedYn (마감사원마스터.퇴직여부) — 'F'→재직, else→퇴직
    private String headquartersName;         // ← [enrichment] SyClosingEmployeeMaster.headquartersName (마감사원마스터.본부명)
    private String branchName;               // ← [enrichment] SyClosingEmployeeMaster.subBranchName (마감사원마스터.지점명)
    private String subBranchName;            // ← [enrichment] SyClosingEmployeeMaster.subBranchName (마감사원마스터.지점명)
    private String centerName;               // ← [enrichment] SyClosingEmployeeMaster.name (마감사원마스터.센터명)
    private String teamName;                 // ← [enrichment] SyClosingEmployeeMaster.teamName (마감사원마스터.팀명)
    private String shareRate;                // ← [미사용] 항상 null — 서비스에서 미설정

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
