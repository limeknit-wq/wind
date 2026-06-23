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
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_지사분담금타입")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayBranchBDGTO.Id.class)
public class PayBranchBDGTO {

    @jakarta.persistence.Id
    @Column(name = "타입코드", length = 30)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "적용율", length = 10)
    private String appliedRate;

    @jakarta.persistence.Id
    @Column(name = "시작구간")
    private Long startRange;

    @jakarta.persistence.Id
    @Column(name = "종료구간")
    private Long endRange;

    @Column(name = "보험사", length = 10)
    private String insuranceCompany;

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
        private String Code;
        private String appliedRate;
        private Long startRange;
        private Long endRange;
    }
}