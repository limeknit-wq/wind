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
@Table(name = "계약_자동차수수료_산출구분")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractAutoCommissionSChType.Id.class)
public class ContractAutoCommissionSChType {

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 10)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "사업용구분", length = 10)
    private String businessCategory;

    @jakarta.persistence.Id
    @Column(name = "우량구분", length = 10)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "항목구분", length = 10)
    private String itemCategory;

    @Column(name = "항목값", length = 50)
    private String item;

    @Column(name = "비고", length = 200)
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
        private String insuranceCompany;
        private String businessCategory;
        private String Category;
        private Long serialNumber;
    }
}