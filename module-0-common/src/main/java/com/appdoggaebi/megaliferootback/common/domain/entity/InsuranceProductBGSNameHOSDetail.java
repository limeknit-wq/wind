package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "보험상품비교설명확인서_상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(InsuranceProductBGSNameHOSDetail.Id.class)
public class InsuranceProductBGSNameHOSDetail {

    @jakarta.persistence.Id
    @Column(name = "상세일련번호")
    private Long detailSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청년월", length = 6)
    private String application;

    @jakarta.persistence.Id
    @Column(name = "신청년월일련번호")
    private Integer applicationSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "보험상품", length = 100)
    private String insuranceProduct;

    @Column(name = "비고", length = 100)
    private String remarks;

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
        private Long detailSerialNumber;
        private String application;
        private Integer applicationSerialNumber;
        private String insuranceCompanyCode;
    }
}