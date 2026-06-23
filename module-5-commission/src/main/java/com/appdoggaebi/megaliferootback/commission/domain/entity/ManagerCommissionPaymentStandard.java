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
@Table(name = "관리자수수료_지급기준")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ManagerCommissionPaymentStandard.Id.class)
public class ManagerCommissionPaymentStandard {

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 10)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 10)
    private String endDate;

    @Column(name = "장기지급", length = 10)
    private String Payment;

    @Column(name = "일반지급", length = 10)
    private String Payment2;

    @Column(name = "자동차지급", length = 10)
    private String autoPayment;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private String teamCode;
        private String employeeCode;
        private String startDate;
        private String endDate;
    }
}