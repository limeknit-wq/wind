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

@Entity
@Table(name = "리치_보험사별지급기준_20220531업적까지")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RichInsuranceCompanyByPaymentStandard20220531OJKkJ.Id.class)
public class RichInsuranceCompanyByPaymentStandard20220531OJKkJ {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "상품종류", length = 50)
    private String productCategory;

    @Column(name = "보험사명", length = 50)
    private String insuranceCompanyName;

    @Column(name = "신계약수당", length = 50)
    private String Contract;

    @Column(name = "유지1차년", length = 50)
    private String maintenance1;

    @Column(name = "유지2차년", length = 50)
    private String maintenance2;

    @Column(name = "유지3차년", length = 50)
    private String maintenance3;

    @Column(name = "유지4차년", length = 50)
    private String maintenance4;

    @Column(name = "유지5차년", length = 50)
    private String maintenance5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String productCategory;
    }
}