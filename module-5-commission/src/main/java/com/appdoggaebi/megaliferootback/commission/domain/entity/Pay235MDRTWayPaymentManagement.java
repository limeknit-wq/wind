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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_235MDRTWay_지급관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Pay235MDRTWayPaymentManagement.Id.class)
public class Pay235MDRTWayPaymentManagement {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "지급회차")
    private Integer paymentInstallment;

    @Column(name = "MDRT년도구분", length = 1)
    private String mDRTYearCategory;

    @Column(name = "구분코드", length = 10)
    private String categoryCode;

    @Column(name = "지급년월직책", length = 10)
    private String payment2;

    @Column(name = "유지율", precision = 5, scale = 1)
    private BigDecimal maintenanceRate;

    @Column(name = "기준유지율", precision = 5, scale = 1)
    private BigDecimal standardMaintenanceRate;

    @Column(name = "유지율달성여부", length = 1)
    private String maintenanceRateYn;

    @Column(name = "직전성적1")
    private Long col1;

    @Column(name = "직전성적2")
    private Long col2;

    @Column(name = "직전성적3")
    private Long col3;

    @Column(name = "직전성적4")
    private Long col4;

    @Column(name = "직전성적5")
    private Long col5;

    @Column(name = "직전성적6")
    private Long col6;

    @Column(name = "성적합계")
    private Long Total;

    @Column(name = "기준성적")
    private Long standard;

    @Column(name = "성적달성여부", length = 1)
    private String Yn;

    @Column(name = "지급가능여부", length = 1)
    private String paymentYn;

    @Column(name = "지급액")
    private Long paymentAmount;

    @Column(name = "지급일자", length = 8)
    private String paymentDate2;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "마감ID")
    private Integer closingID;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String payment;
        private String employeeCode;
    }
}