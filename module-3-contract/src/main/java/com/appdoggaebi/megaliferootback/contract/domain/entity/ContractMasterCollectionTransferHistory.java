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
@Table(name = "계약마스터_수금이관이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMasterCollectionTransferHistory.Id.class)
public class ContractMasterCollectionTransferHistory {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "이관구분", length = 20)
    private String Category;

    @Column(name = "이전수금사원코드", length = 10)
    private String CollectionEmployeeCode;

    @Column(name = "최종수금사원코드", length = 10)
    private String CollectionEmployeeCode2;

    @Column(name = "이관일자", length = 8)
    private String DateValue;

    @Column(name = "이관사유", length = 200)
    private String colUnnamed;

    @Column(name = "등록사원코드", length = 20)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String policyNumber;
        private Integer serialNumber;
    }
}