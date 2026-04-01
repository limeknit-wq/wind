package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FS_SYNTHESIZE_ANALYSIS_V2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FsSYNTHESIZEANALYSISV2.Id.class)
public class FsSYNTHESIZEANALYSISV2 {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "T01_F01")
    private Long t01F01;

    @Column(name = "T01_F02")
    private Long t01F02;

    @Column(name = "T01_F03")
    private Long t01F03;

    @Column(name = "T01_F04")
    private Long t01F04;

    @Column(name = "T01_F05")
    private Long t01F05;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String accyymm;
        private String cdBranch;
    }
}