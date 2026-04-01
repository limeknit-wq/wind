package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_정기보고서_02_수수료현황")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskJGReport02CommissionStatus2.Id.class)
public class RiskJGReport02CommissionStatus2 {

    @jakarta.persistence.Id
    @Column(name = "기준년도", length = 4)
    private String standardYear;

    @jakarta.persistence.Id
    @Column(name = "기준분기", length = 1)
    private String standard;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 20)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @Column(name = "사업단명", length = 80)
    private String businessUnitName;

    @Column(name = "지점명", length = 100)
    private String subBranchName;

    @Column(name = "보험사명", length = 30)
    private String insuranceCompanyName;

    @Column(name = "지급수수료")
    private Long paidCommission;

    @Column(name = "순서3")
    private Long sortOrder3;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String standardYear;
        private String standard;
        private String storeCode;
        private String subBranchCode;
        private String insuranceCompanyCode;
    }
}