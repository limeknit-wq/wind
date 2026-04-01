package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "RMS_사원보증")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RmsEmployeeGuarantee.Id.class)
public class RmsEmployeeGuarantee {

    @jakarta.persistence.Id
    @Column(name = "적용월", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "보증보험", length = 20)
    private String guaranteeInsurance;

    @Column(name = "보험증권번호", length = 100)
    private String insurancePolicyNumber;

    @Column(name = "가입금액")
    private Long Amount;

    @Column(name = "인정금액")
    private Long Amount2;

    @Column(name = "적립금한도")
    private Long accumulation;

    @Column(name = "시작일자", length = 10)
    private String startDate;

    @Column(name = "종료일자", length = 10)
    private String endDate;

    @Column(name = "계약시작일자", length = 10)
    private String contractStartDate;

    @Column(name = "계약종료일자", length = 10)
    private String contractEndDate;

    @Column(name = "갱신일자", length = 10)
    private String DateValue;

    @Column(name = "연대보증인", length = 100)
    private String Guarantee;

    @Column(name = "보증인관계1", length = 10)
    private String guarantee1;

    @Column(name = "보증인내용1", length = 100)
    private String guaranteeContent1;

    @Column(name = "보증인2", length = 100)
    private String guarantee2;

    @Column(name = "보증인관계2", length = 10)
    private String guarantee22;

    @Column(name = "보증인내용2", length = 100)
    private String guaranteeContent2;

    @Column(name = "보증인3", length = 100)
    private String guarantee3;

    @Column(name = "보증인관계3", length = 10)
    private String guarantee32;

    @Column(name = "보증인내용3", length = 100)
    private String guaranteeContent3;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private Long seq;
    }
}