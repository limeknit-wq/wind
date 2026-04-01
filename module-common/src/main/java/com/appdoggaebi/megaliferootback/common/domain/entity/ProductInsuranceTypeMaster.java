package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "상품보종마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ProductInsuranceTypeMaster.Id.class)
public class ProductInsuranceTypeMaster {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "보험사상품코드", length = 20)
    private String insuranceProductCode;

    @Column(name = "보종명", length = 30)
    private String insuranceTypeName;

    @Column(name = "보종상세코드", length = 10)
    private String insuranceTypeDetailCode;

    @Column(name = "등록구분", length = 10)
    private String registrationCategory;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String productName;
        private String insuranceTypeCode;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
    }
}