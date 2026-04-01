package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_내근_급여마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeNGSalaryMaster.Id.class)
public class EmployeeNGSalaryMaster {

    @jakarta.persistence.Id
    @Column(name = "항목코드")
    private Integer itemCode;

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "항목구분", length = 5)
    private String itemCategory;

    @jakarta.persistence.Id
    @Column(name = "급여항목명", length = 80)
    private String salaryItemName;

    @Column(name = "지급일자", length = 8)
    private String paymentDate2;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "행번호")
    private Integer Number;

    @Column(name = "열번호")
    private Integer Number2;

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
        private Integer itemCode;
        private String payment;
        private String itemCategory;
        private String salaryItemName;
    }
}