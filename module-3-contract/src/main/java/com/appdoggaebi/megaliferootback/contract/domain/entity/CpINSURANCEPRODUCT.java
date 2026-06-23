package com.appdoggaebi.megaliferootback.contract.domain.entity;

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
@Table(name = "CP_INSURANCE_PRODUCT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CpINSURANCEPRODUCT.Id.class)
public class CpINSURANCEPRODUCT {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "CD_PRODUCT", length = 10)
    private String cdProduct;

    @Column(name = "NM_PRODUCT", length = 100)
    private String nmProduct;

    @Column(name = "BOJONG_CODE", length = 10)
    private String bojongCode;

    @Column(name = "INS_TERM", length = 10)
    private String insTerm;

    @Column(name = "NAP_TERM", length = 10)
    private String napTerm;

    @Column(name = "NAP_CYCLE", length = 10)
    private String napCycle;

    @Column(name = "AGE_START")
    private Integer ageStart;

    @Column(name = "AGE_END")
    private Integer ageEnd;

    @Column(name = "FEATURE", columnDefinition = "nvarchar(max)")
    private String feature;

    @Column(name = "ASSURED", columnDefinition = "nvarchar(max)")
    private String assured;

    @Column(name = "EXAMPLE", columnDefinition = "nvarchar(max)")
    private String example;

    @Column(name = "SALES_SDT", length = 8)
    private String salesSdt;

    @Column(name = "SALES_EDT", length = 8)
    private String salesEdt;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long seqno;
        private String isrcorpcd;
    }
}