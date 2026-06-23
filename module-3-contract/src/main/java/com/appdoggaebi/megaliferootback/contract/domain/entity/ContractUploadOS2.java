package com.appdoggaebi.megaliferootback.contract.domain.entity;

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
@Table(name = "계약업로드_옵션")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractUploadOS2.Id.class)
public class ContractUploadOS2 {

    @jakarta.persistence.Id
    @Column(name = "구분", length = 10)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호_옵션1", length = 1)
    private String policyNumber_1;

    @Column(name = "증권번호_옵션2", length = 1)
    private String policyNumber_2;

    @Column(name = "증권번호_옵션3", length = 1)
    private String policyNumber_3;

    @Column(name = "증권번호_옵션3_값1", length = 3)
    private String policyNumber_3_1;

    @Column(name = "증권번호_옵션4", length = 1)
    private String policyNumber_4;

    @Column(name = "증권번호_옵션4_값1", length = 3)
    private String policyNumber_4_1;

    @Column(name = "증권번호_옵션4_값2", length = 3)
    private String policyNumber_4_2;

    @Column(name = "최종월도_옵션1", length = 1)
    private String col1;

    @Column(name = "최종월도_옵션2", length = 1)
    private String col2;

    @Column(name = "납입일자_옵션1", length = 1)
    private String paymentDate_1;

    @Column(name = "납입일자_옵션2", length = 1)
    private String paymentDate_2;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String category;
        private String insuranceCompanyCode;
    }
}