package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "OG_BRANCHCLASS_EVAL")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OgBRANCHCLASSEval.Id.class)
public class OgBRANCHCLASSEval {

    @jakarta.persistence.Id
    @Column(name = "EVAL_YYYY", length = 4)
    private String evalYyyy;

    @jakarta.persistence.Id
    @Column(name = "QUARTER", length = 1)
    private String quarter;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "NM_BRANCH", length = 50)
    private String nmBranch;

    @Column(name = "B_MON1")
    private Long bMon1;

    @Column(name = "B_MON2")
    private Long bMon2;

    @Column(name = "B_MON3")
    private Long bMon3;

    @Column(name = "B_AVER")
    private Long bAver;

    @Column(name = "U_MON1")
    private Long uMon1;

    @Column(name = "U_MON2")
    private Long uMon2;

    @Column(name = "U_MON3")
    private Long uMon3;

    @Column(name = "U_AVER")
    private Long uAver;

    @Column(name = "M_MON1")
    private Long mMon1;

    @Column(name = "M_MON2")
    private Long mMon2;

    @Column(name = "M_MON3")
    private Long mMon3;

    @Column(name = "M_AVER")
    private Long mAver;

    @Column(name = "S_MON1")
    private Long sMon1;

    @Column(name = "S_MON2")
    private Long sMon2;

    @Column(name = "S_MON3")
    private Long sMon3;

    @Column(name = "S_AVER")
    private Long sAver;

    @Column(name = "C_MON1")
    private Long cMon1;

    @Column(name = "C_MON2")
    private Long cMon2;

    @Column(name = "C_MON3")
    private Long cMon3;

    @Column(name = "C_AVER")
    private Long cAver;

    @Column(name = "U_MOJI1")
    private Long uMoji1;

    @Column(name = "U_YUJI1")
    private Long uYuji1;

    @Column(name = "U_RAT1", precision = 10, scale = 4)
    private BigDecimal uRat1;

    @Column(name = "U_MOJI2")
    private Long uMoji2;

    @Column(name = "U_YUJI2")
    private Long uYuji2;

    @Column(name = "U_RAT2", precision = 10, scale = 4)
    private BigDecimal uRat2;

    @Column(name = "U_MOJI3")
    private Long uMoji3;

    @Column(name = "U_YUJI3")
    private Long uYuji3;

    @Column(name = "U_RAT3", precision = 10, scale = 4)
    private BigDecimal uRat3;

    @Column(name = "U_MOJITOT")
    private Long uMojitot;

    @Column(name = "U_YUJITOT")
    private Long uYujitot;

    @Column(name = "U_RATA", precision = 10, scale = 4)
    private BigDecimal uRata;

    @Column(name = "N_CNT1")
    private Long nCnt1;

    @Column(name = "N_CNT2")
    private Long nCnt2;

    @Column(name = "N_CNT3")
    private Long nCnt3;

    @Column(name = "N_CNTTOT")
    private Long nCnttot;

    @Column(name = "B_CNT1")
    private Long bCnt1;

    @Column(name = "B_CNT2")
    private Long bCnt2;

    @Column(name = "B_CNT3")
    private Long bCnt3;

    @Column(name = "B_CNTTOT")
    private Long bCnttot;

    @Column(name = "BN_RATE", precision = 10, scale = 4)
    private BigDecimal bnRate;

    @Column(name = "CUR_GRADE", length = 10)
    private String curGrade;

    @Column(name = "EVAL_U")
    private Long evalU;

    @Column(name = "EVAL_M")
    private Long evalM;

    @Column(name = "EVAL_S")
    private Long evalS;

    @Column(name = "EVAL_R", precision = 10, scale = 4)
    private BigDecimal evalR;

    @Column(name = "EVAL_SCORE")
    private Integer evalScore;

    @Column(name = "YN_ACHIEVE", length = 1)
    private String ynAchieve;

    @Column(name = "EVAL_GRADE", length = 10)
    private String evalGrade;

    @Column(name = "SALES_MON")
    private Integer salesMon;

    @Column(name = "EVAL_MON")
    private Integer evalMon;

    @Column(name = "SAL_GRADE", length = 10)
    private String salGrade;

    @Column(name = "MON_GRADE", length = 10)
    private String monGrade;

    @Column(name = "APY_GRADE", length = 10)
    private String apyGrade;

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
        private String cdBranch;
    }
}