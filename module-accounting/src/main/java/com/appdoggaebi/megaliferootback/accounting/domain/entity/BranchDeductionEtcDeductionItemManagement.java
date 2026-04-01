package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "지사공제_기타공제_항목관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BranchDeductionEtcDeductionItemManagement.Id.class)
public class BranchDeductionEtcDeductionItemManagement {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "공제_대분류코드", length = 10)
    private String deduction_ClassificationCode;

    @jakarta.persistence.Id
    @Column(name = "공제_항목코드", length = 10)
    private String deduction_ItemCode;

    @jakarta.persistence.Id
    @Column(name = "공제_상세코드", length = 10)
    private String deduction_DetailCode;

    @Column(name = "공제구분", length = 50)
    private String deductionCategory;

    @Column(name = "공제항목명", length = 50)
    private String deductionItemName;

    @Column(name = "사용여부", length = 1)
    private String useYn;

    @Column(name = "단가")
    private Long colUnnamed;

    @Column(name = "배송비")
    private Long colUnnamed2;

    @Column(name = "최소수량")
    private Long colUnnamed3;

    @Column(name = "최소금액")
    private Long Amount;

    @Column(name = "내용", length = 100)
    private String content;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "업체직접신청", length = 50)
    private String Application;

    @Column(name = "순서")
    private Integer sortOrder;

    @Column(name = "과거코드", length = 50)
    private String Code;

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
        private Long serialNumber;
        private String deduction_ClassificationCode;
        private String deduction_ItemCode;
        private String deduction_DetailCode;
    }
}