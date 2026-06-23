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
@Table(name = "RAW2_교보생명_전월미유지")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KyoboLifePreviousMonthMMaintenance.Id.class)
public class Raw2KyoboLifePreviousMonthMMaintenance {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사업팀", length = 50)
    private String businessTeam;

    @jakarta.persistence.Id
    @Column(name = "대리점명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "본점코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "마감월", length = 10)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "모집사원번호", length = 50)
    private String recruitEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 10)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "계약세부상태", length = 10)
    private String contractStatus2;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "종결구분", length = 10)
    private String categoryAlt;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "인수구분코드", length = 50)
    private String CategoryCode;

    @jakarta.persistence.Id
    @Column(name = "모집자현기관코드", length = 50)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "모집사원입사일자", length = 10)
    private String recruitEmployeeJoinDate;

    @jakarta.persistence.Id
    @Column(name = "모집사원해촉일자", length = 10)
    private String recruitEmployeeDismissalDate;

    @jakarta.persistence.Id
    @Column(name = "종결일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "유지회차")
    private Integer maintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "총환산월초1차년도")
    private Long totalConvertedMonthStart1Year;

    @jakarta.persistence.Id
    @Column(name = "총환산월초2차년도")
    private Long totalConvertedMonthStart2Year;

    @jakarta.persistence.Id
    @Column(name = "월P")
    private Long P;

    @jakarta.persistence.Id
    @Column(name = "CGAP")
    private Long cgap;

    @jakarta.persistence.Id
    @Column(name = "GAP")
    private Long gap;

    @jakarta.persistence.Id
    @Column(name = "감액후GAP")
    private Long GAP;

    @jakarta.persistence.Id
    @Column(name = "환수CGAP")
    private Long refundCGAP;

    @jakarta.persistence.Id
    @Column(name = "환수고객설계커미션")
    private Long refundCustomer;

    @jakarta.persistence.Id
    @Column(name = "환수계약유지커미션")
    private Long refundContractMaintenance;

    @jakarta.persistence.Id
    @Column(name = "성과커미션환수금액")
    private Long performanceRefundAmount;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String businessTeam;
        private String Name;
        private String Code;
        private String closing;
        private String policyNumber;
        private String productCode;
        private String recruitEmployeeNumber;
        private String category;
        private String contractStatus;
        private String contractStatus2;
        private String colUnnamed;
        private String categoryAlt;
        private String contractDate;
        private String CategoryCode;
        private String recruiterCode;
        private String recruitEmployeeJoinDate;
        private String recruitEmployeeDismissalDate;
        private String DateValue;
        private Integer maintenanceInstallment;
        private Long totalConvertedMonthStart1Year;
        private Long totalConvertedMonthStart2Year;
        private Long P;
        private Long cgap;
        private Long gap;
        private Long GAP;
        private Long refundCGAP;
        private Long refundCustomer;
        private Long refundContractMaintenance;
        private Long performanceRefundAmount;
    }
}