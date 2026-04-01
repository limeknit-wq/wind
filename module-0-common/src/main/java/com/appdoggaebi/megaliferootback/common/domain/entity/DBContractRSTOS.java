package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "DB계약_리스트_임시")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(DBContractRSTOS.Id.class)
public class DBContractRSTOS {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "업체코드", length = 10)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "접수년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "접수회차", length = 3)
    private String Installment;

    @jakarta.persistence.Id
    @Column(name = "사용료")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "접수번호", length = 30)
    private String Number;

    @Column(name = "지점명", length = 80)
    private String subBranchName;

    @Column(name = "담당자", length = 80)
    private String manager;

    @Column(name = "사번", length = 10)
    private String colUnnamed3;

    @Column(name = "고객명", length = 100)
    private String customerName;

    @Column(name = "고객연락처", length = 30)
    private String customer;

    @Column(name = "고객휴대폰", length = 30)
    private String customerMobile;

    @Column(name = "업체지시일", length = 30)
    private String colUnnamed4;

    @Column(name = "업체지시시각", length = 30)
    private String colUnnamed5;

    @Column(name = "희망지역1", length = 100)
    private String col1;

    @Column(name = "희망지역2", length = 100)
    private String col2;

    @Column(name = "주소", length = 300)
    private String colUnnamed6;

    @Column(name = "고객상담유무", length = 1)
    private String customer2;

    @Column(name = "계약체결건수")
    private Integer contractCount;

    @Column(name = "선물신청상태", length = 1)
    private String ApplicationStatus;

    @Column(name = "선물신청일자", length = 8)
    private String RequestDate;

    @Column(name = "처리완료일자", length = 8)
    private String processingDateValue;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String Code;
        private String colUnnamed;
        private String Installment;
        private Long colUnnamed2;
        private String registerEmployeeCode;
        private String modifyEmployeeCode;
    }
}