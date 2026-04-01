package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_동일계약자_기본자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskDOContractJGBData.Id.class)
public class RiskDOContractJGBData {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "수금지점코드", length = 10)
    private String collectionSubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "수금사원코드", length = 10)
    private String collectionEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "건수")
    private Integer count;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String baseMonth;
        private String collectionSubBranchCode;
        private String collectionEmployeeCode;
        private String contractorName;
    }
}