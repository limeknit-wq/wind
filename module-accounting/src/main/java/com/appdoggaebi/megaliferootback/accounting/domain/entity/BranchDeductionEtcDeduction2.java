package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "지사공제_기타공제2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BranchDeductionEtcDeduction2.Id.class)
public class BranchDeductionEtcDeduction2 {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "항목구분", length = 10)
    private String itemCategory;

    @Column(name = "입력구분", length = 10)
    private String Category;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "공제금액")
    private Long deductionAmount;

    @Column(name = "공제내용", length = 100)
    private String deductionContent;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "상태", length = 10)
    private String status;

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
        private Long serialNumber;
    }
}