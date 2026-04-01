package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_BRANCH_YEAR_NOTACCOUNT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrBRANCHYearNOTACCOUNT.Id.class)
public class BrBRANCHYearNOTACCOUNT {

    @jakarta.persistence.Id
    @Column(name = "ACCYYYY", length = 4)
    private String accyyyy;

    @jakarta.persistence.Id
    @Column(name = "CD_REGION", length = 10)
    private String cdRegion;

    @jakarta.persistence.Id
    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "JCOUNT_M01")
    private Integer jcountM01;

    @Column(name = "WCOUNT_M01")
    private Integer wcountM01;

    @Column(name = "UCOUNT_M01")
    private Integer ucountM01;

    @Column(name = "MNAPP_M01")
    private Long mnappM01;

    @Column(name = "FNAPP_M01")
    private Long fnappM01;

    @Column(name = "PREM_M01")
    private Long premM01;

    @Column(name = "FREM_M01")
    private Long fremM01;

    @Column(name = "MOJI_M01")
    private Long mojiM01;

    @Column(name = "YUJI_M01")
    private Long yujiM01;

    @Column(name = "JCOUNT_M02")
    private Integer jcountM02;

    @Column(name = "WCOUNT_M02")
    private Integer wcountM02;

    @Column(name = "UCOUNT_M02")
    private Integer ucountM02;

    @Column(name = "MNAPP_M02")
    private Long mnappM02;

    @Column(name = "FNAPP_M02")
    private Long fnappM02;

    @Column(name = "PREM_M02")
    private Long premM02;

    @Column(name = "FREM_M02")
    private Long fremM02;

    @Column(name = "MOJI_M02")
    private Long mojiM02;

    @Column(name = "YUJI_M02")
    private Long yujiM02;

    @Column(name = "JCOUNT_M03")
    private Integer jcountM03;

    @Column(name = "WCOUNT_M03")
    private Integer wcountM03;

    @Column(name = "UCOUNT_M03")
    private Integer ucountM03;

    @Column(name = "MNAPP_M03")
    private Long mnappM03;

    @Column(name = "FNAPP_M03")
    private Long fnappM03;

    @Column(name = "PREM_M03")
    private Long premM03;

    @Column(name = "FREM_M03")
    private Long fremM03;

    @Column(name = "MOJI_M03")
    private Long mojiM03;

    @Column(name = "YUJI_M03")
    private Long yujiM03;

    @Column(name = "JCOUNT_M04")
    private Integer jcountM04;

    @Column(name = "WCOUNT_M04")
    private Integer wcountM04;

    @Column(name = "UCOUNT_M04")
    private Integer ucountM04;

    @Column(name = "MNAPP_M04")
    private Long mnappM04;

    @Column(name = "FNAPP_M04")
    private Long fnappM04;

    @Column(name = "PREM_M04")
    private Long premM04;

    @Column(name = "FREM_M04")
    private Long fremM04;

    @Column(name = "MOJI_M04")
    private Long mojiM04;

    @Column(name = "YUJI_M04")
    private Long yujiM04;

    @Column(name = "JCOUNT_M05")
    private Integer jcountM05;

    @Column(name = "WCOUNT_M05")
    private Integer wcountM05;

    @Column(name = "UCOUNT_M05")
    private Integer ucountM05;

    @Column(name = "MNAPP_M05")
    private Long mnappM05;

    @Column(name = "FNAPP_M05")
    private Long fnappM05;

    @Column(name = "PREM_M05")
    private Long premM05;

    @Column(name = "FREM_M05")
    private Long fremM05;

    @Column(name = "MOJI_M05")
    private Long mojiM05;

    @Column(name = "YUJI_M05")
    private Long yujiM05;

    @Column(name = "JCOUNT_M06")
    private Integer jcountM06;

    @Column(name = "WCOUNT_M06")
    private Integer wcountM06;

    @Column(name = "UCOUNT_M06")
    private Integer ucountM06;

    @Column(name = "MNAPP_M06")
    private Long mnappM06;

    @Column(name = "FNAPP_M06")
    private Long fnappM06;

    @Column(name = "PREM_M06")
    private Long premM06;

    @Column(name = "FREM_M06")
    private Long fremM06;

    @Column(name = "MOJI_M06")
    private Long mojiM06;

    @Column(name = "YUJI_M06")
    private Long yujiM06;

    @Column(name = "JCOUNT_M07")
    private Integer jcountM07;

    @Column(name = "WCOUNT_M07")
    private Integer wcountM07;

    @Column(name = "UCOUNT_M07")
    private Integer ucountM07;

    @Column(name = "MNAPP_M07")
    private Long mnappM07;

    @Column(name = "FNAPP_M07")
    private Long fnappM07;

    @Column(name = "PREM_M07")
    private Long premM07;

    @Column(name = "FREM_M07")
    private Long fremM07;

    @Column(name = "MOJI_M07")
    private Long mojiM07;

    @Column(name = "YUJI_M07")
    private Long yujiM07;

    @Column(name = "JCOUNT_M08")
    private Integer jcountM08;

    @Column(name = "WCOUNT_M08")
    private Integer wcountM08;

    @Column(name = "UCOUNT_M08")
    private Integer ucountM08;

    @Column(name = "MNAPP_M08")
    private Long mnappM08;

    @Column(name = "FNAPP_M08")
    private Long fnappM08;

    @Column(name = "PREM_M08")
    private Long premM08;

    @Column(name = "FREM_M08")
    private Long fremM08;

    @Column(name = "MOJI_M08")
    private Long mojiM08;

    @Column(name = "YUJI_M08")
    private Long yujiM08;

    @Column(name = "JCOUNT_M09")
    private Integer jcountM09;

    @Column(name = "WCOUNT_M09")
    private Integer wcountM09;

    @Column(name = "UCOUNT_M09")
    private Integer ucountM09;

    @Column(name = "MNAPP_M09")
    private Long mnappM09;

    @Column(name = "FNAPP_M09")
    private Long fnappM09;

    @Column(name = "PREM_M09")
    private Long premM09;

    @Column(name = "FREM_M09")
    private Long fremM09;

    @Column(name = "MOJI_M09")
    private Long mojiM09;

    @Column(name = "YUJI_M09")
    private Long yujiM09;

    @Column(name = "JCOUNT_M10")
    private Integer jcountM10;

    @Column(name = "WCOUNT_M10")
    private Integer wcountM10;

    @Column(name = "UCOUNT_M10")
    private Integer ucountM10;

    @Column(name = "MNAPP_M10")
    private Long mnappM10;

    @Column(name = "FNAPP_M10")
    private Long fnappM10;

    @Column(name = "PREM_M10")
    private Long premM10;

    @Column(name = "FREM_M10")
    private Long fremM10;

    @Column(name = "MOJI_M10")
    private Long mojiM10;

    @Column(name = "YUJI_M10")
    private Long yujiM10;

    @Column(name = "JCOUNT_M11")
    private Integer jcountM11;

    @Column(name = "WCOUNT_M11")
    private Integer wcountM11;

    @Column(name = "UCOUNT_M11")
    private Integer ucountM11;

    @Column(name = "MNAPP_M11")
    private Long mnappM11;

    @Column(name = "FNAPP_M11")
    private Long fnappM11;

    @Column(name = "PREM_M11")
    private Long premM11;

    @Column(name = "FREM_M11")
    private Long fremM11;

    @Column(name = "MOJI_M11")
    private Long mojiM11;

    @Column(name = "YUJI_M11")
    private Long yujiM11;

    @Column(name = "JCOUNT_M12")
    private Integer jcountM12;

    @Column(name = "WCOUNT_M12")
    private Integer wcountM12;

    @Column(name = "UCOUNT_M12")
    private Integer ucountM12;

    @Column(name = "MNAPP_M12")
    private Long mnappM12;

    @Column(name = "FNAPP_M12")
    private Long fnappM12;

    @Column(name = "PREM_M12")
    private Long premM12;

    @Column(name = "FREM_M12")
    private Long fremM12;

    @Column(name = "MOJI_M12")
    private Long mojiM12;

    @Column(name = "YUJI_M12")
    private Long yujiM12;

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
        private String accyyyy;
        private String cdRegion;
        private String cdDivision;
        private String cdBranch;
    }
}