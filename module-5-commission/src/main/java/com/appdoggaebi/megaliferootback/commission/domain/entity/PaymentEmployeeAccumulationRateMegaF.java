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
@Table(name = "지급_사원적립율_메가에프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PaymentEmployeeAccumulationRateMegaF.Id.class)
public class PaymentEmployeeAccumulationRateMegaF {

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @Column(name = "센터코드", length = 10)
    private String centerCode;

    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "적립율", precision = 10, scale = 3)
    private BigDecimal accumulationRate;

    @Column(name = "적립금한도액")
    private Long accumulation;

    @Column(name = "위험분담적립율", precision = 10, scale = 3)
    private BigDecimal accumulationRateAlt;

    @Column(name = "위험분담금한도액")
    private Long colUnnamed;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "VFC사원코드", length = 10)
    private String vFCEmployeeCode;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long seq;
        private String employeeCode;
    }
}