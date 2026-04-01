package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "상품보험사별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ProductInsuranceCompanyBy.Id.class)
public class ProductInsuranceCompanyBy {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "보험상품코드", length = 10)
    private String insuranceProductCode;

    @Column(name = "보험상품명", length = 100)
    private String insuranceProductName;

    @Column(name = "상품군코드", length = 10)
    private String productGroupCode;

    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "보종상세코드", length = 10)
    private String insuranceTypeDetailCode;

    @Column(name = "보험사보종명", length = 50)
    private String insuranceCompanyInsuranceTypeName;

    @Column(name = "사용유무", length = 1)
    private String colUnnamed;

    @Column(name = "KGA보종코드", length = 10)
    private String kGAInsuranceTypeCode;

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
        private String insuranceCompanyCode;
        private String insuranceProductCode;
    }
}