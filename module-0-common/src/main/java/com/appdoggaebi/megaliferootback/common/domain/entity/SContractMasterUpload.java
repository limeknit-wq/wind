package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "신계약마스터_업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SContractMasterUpload.Id.class)
public class SContractMasterUpload {

    @jakarta.persistence.Id
    @Column(name = "작업일자", length = 8)
    private String workDate;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "접수상태", length = 20)
    private String receiptStatus;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "신계약여부", length = 1)
    private String contractYnAlt;

    @Column(name = "계약반영여부", length = 1)
    private String contractYn;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String workDate;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String receiptStatus;
    }
}