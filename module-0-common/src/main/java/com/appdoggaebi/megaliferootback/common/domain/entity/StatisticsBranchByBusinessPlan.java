package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "통계_지사별사업계획")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StatisticsBranchByBusinessPlan.Id.class)
public class StatisticsBranchByBusinessPlan {

    @jakarta.persistence.Id
    @Column(name = "BIZ_YYYY", length = 4)
    private String bizYyyy;

    @jakarta.persistence.Id
    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @jakarta.persistence.Id
    @Column(name = "BIZ_GUBUN", length = 10)
    private String bizGubun;

    @Column(name = "NM_DIVISION", length = 30)
    private String nmDivision;

    @Column(name = "PYEAR_AVG")
    private Long pyearAvg;

    @Column(name = "MON_01")
    private Long mon01;

    @Column(name = "MON_02")
    private Long mon02;

    @Column(name = "MON_03")
    private Long mon03;

    @Column(name = "MON_04")
    private Long mon04;

    @Column(name = "MON_05")
    private Long mon05;

    @Column(name = "MON_06")
    private Long mon06;

    @Column(name = "MON_07")
    private Long mon07;

    @Column(name = "MON_08")
    private Long mon08;

    @Column(name = "MON_09")
    private Long mon09;

    @Column(name = "MON_10")
    private Long mon10;

    @Column(name = "MON_11")
    private Long mon11;

    @Column(name = "MON_12")
    private Long mon12;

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
        private String bizYyyy;
        private String cdDivision;
        private String bizGubun;
    }
}