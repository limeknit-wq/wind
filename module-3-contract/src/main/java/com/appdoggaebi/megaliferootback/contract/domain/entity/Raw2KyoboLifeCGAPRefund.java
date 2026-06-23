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
@Table(name = "RAW2_교보생명_CGAP환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KyoboLifeCGAPRefund.Id.class)
public class Raw2KyoboLifeCGAPRefund {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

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
    @Column(name = "마감월", length = 50)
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
    @Column(name = "구분", length = 50)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "모집자현기관코드", length = 50)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "모집사원입사일자", length = 50)
    private String recruitEmployeeJoinDate;

    @jakarta.persistence.Id
    @Column(name = "모집사원해촉일자", length = 50)
    private String recruitEmployeeDismissalDate;

    @jakarta.persistence.Id
    @Column(name = "종결일자", length = 50)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "유지회차", columnDefinition = "float")
    private Double maintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "총환산월초1", columnDefinition = "float")
    private Double totalConvertedMonthStart1;

    @jakarta.persistence.Id
    @Column(name = "총환산월초2", columnDefinition = "float")
    private Double totalConvertedMonthStart2;

    @jakarta.persistence.Id
    @Column(name = "월P", columnDefinition = "float")
    private Double P;

    @jakarta.persistence.Id
    @Column(name = "CGAP", columnDefinition = "float")
    private Double cgap;

    @jakarta.persistence.Id
    @Column(name = "GAP", columnDefinition = "float")
    private Double gap;

    @jakarta.persistence.Id
    @Column(name = "감액후GAP", columnDefinition = "float")
    private Double GAP;

    @jakarta.persistence.Id
    @Column(name = "환수CGAP", columnDefinition = "float")
    private Double refundCGAP;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDateValue;
        private String businessTeam;
        private String Name;
        private String Code;
        private String closing;
        private String policyNumber;
        private String productCode;
        private String recruitEmployeeNumber;
        private String category;
        private String colUnnamed;
        private String contractDate;
        private String recruiterCode;
        private String recruitEmployeeJoinDate;
        private String recruitEmployeeDismissalDate;
        private String DateValue;
        private Double maintenanceInstallment;
        private Double totalConvertedMonthStart1;
        private Double totalConvertedMonthStart2;
        private Double P;
        private Double cgap;
        private Double gap;
        private Double GAP;
        private Double refundCGAP;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}