package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "수수료기유지지급액업로드_미래라이프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionGMaintenancePaymentOUploadMRROP.Id.class)
public class CommissionGMaintenancePaymentOUploadMRROP {

    @jakarta.persistence.Id
    @Column(name = "마감월", length = 6)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "수수료구분", length = 50)
    private String commissionType;

    @Column(name = "수수료명", length = 100)
    private String commissionName;

    @Column(name = "수금사원코드", length = 15)
    private String collectionEmployeeCode;

    @Column(name = "보험사코드", length = 50)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "보험료")
    private Integer premium;

    @Column(name = "환산보험료")
    private Integer convertedPremium;

    @Column(name = "지급회차")
    private Integer paymentInstallment;

    @Column(name = "지급수수료")
    private Long paidCommission;

    @Column(name = "사업단장코드", length = 15)
    private String businessUnitCodeCode;

    @Column(name = "지사장코드", length = 15)
    private String branchManagerCode;

    @Column(name = "이사코드", length = 15)
    private String Code;

    @Column(name = "본부장코드", length = 15)
    private String headquartersCodeCode;

    @Column(name = "지점장A코드", length = 15)
    private String subBranchCodeACode;

    @Column(name = "지점장코드", length = 15)
    private String subBranchCodeCode;

    @Column(name = "팀장A코드", length = 15)
    private String teamACode;

    @Column(name = "팀장코드", length = 15)
    private String teamCode;

    @Column(name = "추가수수료코드1", length = 15)
    private String CommissionCode1;

    @Column(name = "추가수수료코드2", length = 15)
    private String CommissionCode2;

    @Column(name = "추가수수료코드3", length = 15)
    private String CommissionCode3;

    @Column(name = "추가수수료코드4", length = 15)
    private String CommissionCode4;

    @Column(name = "추가수수료코드5", length = 15)
    private String CommissionCode5;

    @Column(name = "추가수수료코드6", length = 15)
    private String CommissionCode6;

    @Column(name = "추가수수료코드7", length = 15)
    private String CommissionCode7;

    @Column(name = "추가수수료코드8", length = 15)
    private String CommissionCode8;

    @Column(name = "추가수수료코드9", length = 15)
    private String CommissionCode9;

    @Column(name = "추가수수료코드10", length = 15)
    private String CommissionCode10;

    @Column(name = "추가수수료코드11", length = 15)
    private String CommissionCode11;

    @Column(name = "추가수수료코드12", length = 15)
    private String CommissionCode12;

    @Column(name = "추가수수료코드13", length = 15)
    private String CommissionCode13;

    @Column(name = "추가수수료코드14", length = 15)
    private String CommissionCode14;

    @Column(name = "추가수수료코드15", length = 15)
    private String CommissionCode15;

    @Column(name = "사업단장수수료")
    private Long businessUnitCodeCommission;

    @Column(name = "지사장수수료")
    private Long branchManagerCommission;

    @Column(name = "이사수수료")
    private Long Commission;

    @Column(name = "본부장수수료")
    private Long headquartersCodeCommission;

    @Column(name = "지점장A수수료")
    private Long subBranchCodeACommission;

    @Column(name = "지점장수수료")
    private Long subBranchCodeCommission;

    @Column(name = "팀장A수수료")
    private Long teamACommission;

    @Column(name = "팀장수수료")
    private Long teamCommission;

    @Column(name = "추가수수료1")
    private Long Commission1;

    @Column(name = "추가수수료2")
    private Long Commission2;

    @Column(name = "추가수수료3")
    private Long Commission3;

    @Column(name = "추가수수료4")
    private Long Commission4;

    @Column(name = "추가수수료5")
    private Long Commission5;

    @Column(name = "추가수수료6")
    private Long Commission6;

    @Column(name = "추가수수료7")
    private Long Commission7;

    @Column(name = "추가수수료8")
    private Long Commission8;

    @Column(name = "추가수수료9")
    private Long Commission9;

    @Column(name = "추가수수료10")
    private Long Commission10;

    @Column(name = "추가수수료11")
    private Long Commission11;

    @Column(name = "추가수수료12")
    private Long Commission12;

    @Column(name = "추가수수료13")
    private Long Commission13;

    @Column(name = "추가수수료14")
    private Long Commission14;

    @Column(name = "추가수수료15")
    private Long Commission15;

    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "상품종류", length = 100)
    private String productCategory;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closing;
        private Integer seq;
    }
}