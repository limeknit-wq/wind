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
@Table(name = "Pay_조직별분담율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayOrganizationShareRate.Id.class)
public class PayOrganizationShareRate {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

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

    @Column(name = "본부명", length = 50)
    private String headquartersName;

    @Column(name = "지사명", length = 50)
    private String branchName;

    @Column(name = "지점명", length = 50)
    private String subBranchName;

    @Column(name = "팀명", length = 50)
    private String teamName;

    @Column(name = "분담율", precision = 18, scale = 3)
    private BigDecimal contributionRate;

    @Column(name = "관리자사번", length = 20)
    private String managerEmployeeNumber;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private String teamCode;
    }
}