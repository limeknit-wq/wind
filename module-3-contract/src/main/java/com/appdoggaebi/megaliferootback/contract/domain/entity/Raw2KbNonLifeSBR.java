package com.appdoggaebi.megaliferootback.contract.domain.entity;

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

@Entity
@Table(name = "RAW2_KB손보_신비례")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KbNonLifeSBR.Id.class)
public class Raw2KbNonLifeSBR {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 50)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "입금횟수")
    private Integer colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수정보험료")
    private Long modifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "지급환수금액")
    private Long paymentRefundAmount;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 50)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "분할환수회차")
    private Integer RefundInstallment;

    @jakarta.persistence.Id
    @Column(name = "분할환수시작기간", length = 10)
    private String Refund;

    @jakarta.persistence.Id
    @Column(name = "분할환수종료기간", length = 10)
    private String Refund2;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 50)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지사명", length = 50)
    private String branchName;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "사용인명", length = 50)
    private String agentName;

    @jakarta.persistence.Id
    @Column(name = "월납기준보험료")
    private Long StandardPremium;

    @jakarta.persistence.Id
    @Column(name = "유지관리수수료")
    private Long maintenanceManagementCommission;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String contractorName;
        private String productCode;
        private String productName;
        private Integer paymentInstallment;
        private Integer colUnnamed;
        private Long modifiedPremium;
        private Long paymentRefundAmount;
        private String category;
        private Integer RefundInstallment;
        private String Refund;
        private String Refund2;
        private String branchCode;
        private String branchName;
        private String agentCode;
        private String agentName;
        private Long StandardPremium;
        private Long maintenanceManagementCommission;
    }
}