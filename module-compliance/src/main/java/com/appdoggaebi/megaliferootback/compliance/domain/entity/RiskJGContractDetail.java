package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_자기계약_상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskJGContractDetail.Id.class)
public class RiskJGContractDetail {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "모집직상점포", length = 10)
    private String DirectStore;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String baseMonth;
        private String recruitEmployeeCode;
        private String DirectStore;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}