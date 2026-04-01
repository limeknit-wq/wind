package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "보험사별_입보_예금질권")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(InsuranceCompanyByOBOGJG.Id.class)
public class InsuranceCompanyByOBOGJG {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "은행코드", length = 10)
    private String bankCode;

    @jakarta.persistence.Id
    @Column(name = "질권완료일", length = 8)
    private String colUnnamed;

    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "계좌번호", length = 20)
    private String accountNumber;

    @Column(name = "통장만기일", length = 8)
    private String colUnnamed2;

    @Column(name = "상태", length = 10)
    private String status;

    @Column(name = "금액")
    private Long amount;

    @Column(name = "비고", length = 1000)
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
        private String insuranceCompanyCode;
        private String bankCode;
        private String colUnnamed;
    }
}