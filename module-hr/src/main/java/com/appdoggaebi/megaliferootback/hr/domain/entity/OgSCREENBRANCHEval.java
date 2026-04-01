package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "OG_SCREENBRANCH_EVAL")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OgSCREENBRANCHEval.Id.class)
public class OgSCREENBRANCHEval {

    @jakarta.persistence.Id
    @Column(name = "EVAL_YYYY", length = 4)
    private String evalYyyy;

    @jakarta.persistence.Id
    @Column(name = "EVAL_MONTH", length = 6)
    private String evalMonth;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "NM_BRANCH", length = 30)
    private String nmBranch;

    @Column(name = "B_MON1")
    private Long bMon1;

    @Column(name = "U_MON1")
    private Long uMon1;

    @Column(name = "M_MON1")
    private Long mMon1;

    @Column(name = "S_MON1")
    private Long sMon1;

    @Column(name = "EVAL_UGRADE", length = 10)
    private String evalUgrade;

    @Column(name = "EVAL_MGRADE", length = 10)
    private String evalMgrade;

    @Column(name = "EVAL_SGRADE", length = 10)
    private String evalSgrade;

    @Column(name = "FINAL_GRADE", length = 10)
    private String finalGrade;

    @Column(name = "DT_BIRTH", length = 8)
    private String dtBirth;

    @Column(name = "SALES_MON")
    private Integer salesMon;

    @Column(name = "EVAL_MON")
    private Integer evalMon;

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
        private String evalMonth;
        private String cdBranch;
    }
}