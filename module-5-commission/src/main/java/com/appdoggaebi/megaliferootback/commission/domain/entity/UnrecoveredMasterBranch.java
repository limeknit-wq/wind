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
@Table(name = "미환수마스터_지사")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(UnrecoveredMasterBranch.Id.class)
public class UnrecoveredMasterBranch {

    @jakarta.persistence.Id
    @Column(name = "미환수일자", length = 10)
    private String unrecoveredDate;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Column(name = "전일금액")
    private Long previousDayAmount;

    @Column(name = "환수금액")
    private Long refundAmount;

    @Column(name = "당일금액")
    private Long currentDayAmount;

    @Column(name = "비고", length = 255)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String unrecoveredDate;
        private String branchCode;
        private String subBranchCode;
        private String employeeCode;
    }
}