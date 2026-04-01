package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "FS_OFFSITE_SURVEILLANCE_T03")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FsOFFSITESURVEILLANCET03.Id.class)
public class FsOFFSITESURVEILLANCET03 {

    @jakarta.persistence.Id
    @Column(name = "EVAL_YYYY", length = 4)
    private String evalYyyy;

    @jakarta.persistence.Id
    @Column(name = "QUARTER", length = 1)
    private String quarter;

    @jakarta.persistence.Id
    @Column(name = "CD_REGION", length = 10)
    private String cdRegion;

    @jakarta.persistence.Id
    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "T03_F01", length = 6)
    private String t03F01;

    @Column(name = "T03_F02", length = 10)
    private String t03F02;

    @Column(name = "T03_F03")
    private Integer t03F03;

    @Column(name = "T03_F04")
    private Long t03F04;

    @Column(name = "T03_F05")
    private Long t03F05;

    @Column(name = "T03_F06")
    private Long t03F06;

    @Column(name = "T03_F07")
    private Long t03F07;

    @Column(name = "T03_F08")
    private Long t03F08;

    @Column(name = "T03_F09")
    private Long t03F09;

    @Column(name = "T03_F10")
    private Long t03F10;

    @Column(name = "T03_F11")
    private Long t03F11;

    @Column(name = "T03_F12", precision = 10, scale = 4)
    private BigDecimal t03F12;

    @Column(name = "T03_F13")
    private Long t03F13;

    @Column(name = "T03_F14")
    private Long t03F14;

    @Column(name = "T03_F15")
    private Long t03F15;

    @Column(name = "T03_F16")
    private Long t03F16;

    @Column(name = "T03_F17")
    private Long t03F17;

    @Column(name = "T03_F18")
    private Long t03F18;

    @Column(name = "T03_F19")
    private Long t03F19;

    @Column(name = "T03_F20")
    private Long t03F20;

    @Column(name = "T03_F21", precision = 10, scale = 4)
    private BigDecimal t03F21;

    @Column(name = "T03_F22")
    private Long t03F22;

    @Column(name = "T03_F23")
    private Long t03F23;

    @Column(name = "T03_F24")
    private Long t03F24;

    @Column(name = "T03_F25")
    private Long t03F25;

    @Column(name = "T03_F26", precision = 10, scale = 4)
    private BigDecimal t03F26;

    @Column(name = "T03_F27")
    private Long t03F27;

    @Column(name = "T03_F28")
    private Long t03F28;

    @Column(name = "T03_F29")
    private Long t03F29;

    @Column(name = "T03_F30")
    private Long t03F30;

    @Column(name = "T03_F31")
    private Long t03F31;

    @Column(name = "T03_F32")
    private Long t03F32;

    @Column(name = "T03_F33")
    private Long t03F33;

    @Column(name = "T03_F34")
    private Long t03F34;

    @Column(name = "T03_F35", precision = 10, scale = 4)
    private BigDecimal t03F35;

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
        private String evalYyyy;
        private String quarter;
        private String cdRegion;
        private String cdDivision;
        private String cdBranch;
    }
}