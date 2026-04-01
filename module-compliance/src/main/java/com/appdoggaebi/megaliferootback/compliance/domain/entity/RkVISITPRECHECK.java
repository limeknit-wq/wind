package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "RK_VISIT_PRECHECK")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RkVISITPRECHECK.Id.class)
public class RkVISITPRECHECK {

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "SALES_MON")
    private Integer salesMon;

    @jakarta.persistence.Id
    @Column(name = "AF_01")
    private Long af01;

    @jakarta.persistence.Id
    @Column(name = "AF_02")
    private Long af02;

    @jakarta.persistence.Id
    @Column(name = "DF_01")
    private Long df01;

    @jakarta.persistence.Id
    @Column(name = "DF_02")
    private Long df02;

    @jakarta.persistence.Id
    @Column(name = "DF_03")
    private Long df03;

    @jakarta.persistence.Id
    @Column(name = "EF_01")
    private Integer ef01;

    @jakarta.persistence.Id
    @Column(name = "EF_02")
    private Integer ef02;

    @jakarta.persistence.Id
    @Column(name = "EF_03")
    private Integer ef03;

    @jakarta.persistence.Id
    @Column(name = "EF_04")
    private Integer ef04;

    @jakarta.persistence.Id
    @Column(name = "EF_05")
    private Integer ef05;

    @jakarta.persistence.Id
    @Column(name = "FF_01")
    private Integer ff01;

    @jakarta.persistence.Id
    @Column(name = "FF_02")
    private Integer ff02;

    @jakarta.persistence.Id
    @Column(name = "FF_03")
    private Integer ff03;

    @jakarta.persistence.Id
    @Column(name = "GF_01")
    private Integer gf01;

    @jakarta.persistence.Id
    @Column(name = "GF_02")
    private Integer gf02;

    @jakarta.persistence.Id
    @Column(name = "GF_03")
    private Integer gf03;

    @jakarta.persistence.Id
    @Column(name = "HF_01", precision = 18, scale = 2)
    private BigDecimal hf01;

    @jakarta.persistence.Id
    @Column(name = "HF_02", precision = 18, scale = 2)
    private BigDecimal hf02;

    @jakarta.persistence.Id
    @Column(name = "HF_03", precision = 10, scale = 4)
    private BigDecimal hf03;

    @jakarta.persistence.Id
    @Column(name = "HF_04", precision = 10, scale = 4)
    private BigDecimal hf04;

    @jakarta.persistence.Id
    @Column(name = "HF_05")
    private Long hf05;

    @jakarta.persistence.Id
    @Column(name = "HF_06", precision = 10, scale = 4)
    private BigDecimal hf06;

    @jakarta.persistence.Id
    @Column(name = "IF_01")
    private Integer if01;

    @jakarta.persistence.Id
    @Column(name = "IF_02")
    private Integer if02;

    @jakarta.persistence.Id
    @Column(name = "IF_03")
    private Integer if03;

    @jakarta.persistence.Id
    @Column(name = "JF_01")
    private Integer jf01;

    @jakarta.persistence.Id
    @Column(name = "JF_02")
    private Integer jf02;

    @jakarta.persistence.Id
    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @jakarta.persistence.Id
    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @jakarta.persistence.Id
    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @jakarta.persistence.Id
    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Column(name = "GB_COMPANY", length = 30)
    private String gbCompany;

    @Column(name = "OUT_COMPANY", length = 10)
    private String outCompany;

    @Column(name = "DT_BIRTH", length = 8)
    private String dtBirth;

    @Column(name = "DT_OPEN", length = 8)
    private String dtOpen;

    @Column(name = "CD_RISKTYPE", length = 30)
    private String cdRisktype;

    @Column(name = "AD_F01", length = 10)
    private String adF01;

    @Column(name = "AD_F02", length = 10)
    private String adF02;

    @Column(name = "AD_F03", length = 10)
    private String adF03;

    @Column(name = "AD_F04", length = 50)
    private String adF04;

    @Column(name = "BF_01", length = 30)
    private String bf01;

    @Column(name = "BF_02", length = 30)
    private String bf02;

    @Column(name = "CF_01", length = 30)
    private String cf01;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String cdBranch;
        private Integer salesMon;
        private Long af01;
        private Long af02;
        private Long df01;
        private Long df02;
        private Long df03;
        private Integer ef01;
        private Integer ef02;
        private Integer ef03;
        private Integer ef04;
        private Integer ef05;
        private Integer ff01;
        private Integer ff02;
        private Integer ff03;
        private Integer gf01;
        private Integer gf02;
        private Integer gf03;
        private BigDecimal hf01;
        private BigDecimal hf02;
        private BigDecimal hf03;
        private BigDecimal hf04;
        private Long hf05;
        private BigDecimal hf06;
        private Integer if01;
        private Integer if02;
        private Integer if03;
        private Integer jf01;
        private Integer jf02;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModify;
        private LocalDateTime dtModify;
    }
}