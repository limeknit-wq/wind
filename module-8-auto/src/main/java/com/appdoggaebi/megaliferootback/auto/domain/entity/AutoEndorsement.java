package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "자동차_배서")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AutoEndorsement.Id.class)
public class AutoEndorsement {

    @jakarta.persistence.Id
    @Column(name = "계약번호")
    private Long contractNumber;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 10)
    private String DateValue;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "배서구분", length = 10)
    private String endorsementType;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환급금액")
    private Long Amount;

    @Column(name = "차량대체", length = 1)
    private String vehicleReplacement;

    @Column(name = "운전자변경", length = 1)
    private String Change;

    @Column(name = "담보변경", length = 1)
    private String Change2;

    @Column(name = "기타", length = 1)
    private String etc;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long contractNumber;
        private Integer seq;
        private String insuranceCompanyCode;
        private String DateValue;
    }
}