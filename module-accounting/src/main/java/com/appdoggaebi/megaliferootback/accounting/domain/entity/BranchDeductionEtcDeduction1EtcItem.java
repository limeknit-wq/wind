package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "지사공제_기타공제1_기타항목")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BranchDeductionEtcDeduction1EtcItem.Id.class)
public class BranchDeductionEtcDeduction1EtcItem {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "항목구분", length = 50)
    private String itemCategory;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "적요", length = 100)
    private String colUnnamed;

    @Column(name = "공제액")
    private Long deductionAmount;

    @Column(name = "비고", length = 300)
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
        private String performanceMonth;
        private String requestDate;
        private String branchCode;
        private String subBranchCode;
        private String itemCategory;
        private Long serialNumber;
    }
}