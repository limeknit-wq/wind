package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV5_PREMIUM_PAYDATA_CAR")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5PREMIUMPAYDATACar.Id.class)
public class Fav5PREMIUMPAYDATACar {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @jakarta.persistence.Id
    @Column(name = "CONTRACT_GB", length = 10)
    private String contractGb;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "YOUNGSU_DT", length = 8)
    private String youngsuDt;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "JOIN_CODE", length = 20)
    private String joinCode;

    @Column(name = "PAIDTIMES")
    private Integer paidtimes;

    @Column(name = "CAR_NUMBER", length = 20)
    private String carNumber;

    @Column(name = "CONTRACTOR_NM", length = 50)
    private String contractorNm;

    @Column(name = "INSURANTOR_NM", length = 50)
    private String insurantorNm;

    @Column(name = "P_JUMIN", length = 15)
    private String pJumin;

    @Column(name = "MON_PREMIUM")
    private Long monPremium;

    @Column(name = "MULGUN_GRADE", length = 10)
    private String mulgunGrade;

    @Column(name = "INSURE_TYPE", length = 10)
    private String insureType;

    @Column(name = "INSU_AREA", length = 10)
    private String insuArea;

    @Column(name = "GONGDONG", length = 10)
    private String gongdong;

    @Column(name = "JOB_GUBUN", length = 10)
    private String jobGubun;

    @Column(name = "JABO_RECRUIT")
    private Long jaboRecruit;

    @Column(name = "JABO_OVERRIDE")
    private Long jaboOverride;

    @Column(name = "ISR_RATE", precision = 10, scale = 4)
    private BigDecimal isrRate;

    @Column(name = "PAY_RATE", precision = 10, scale = 4)
    private BigDecimal payRate;

    @Column(name = "PAY_CHARGE")
    private Long payCharge;

    @Column(name = "RST_RATE", precision = 10, scale = 4)
    private BigDecimal rstRate;

    @Column(name = "RST_CHARGE")
    private Long rstCharge;

    @Column(name = "BRPAY_RATE", precision = 10, scale = 4)
    private BigDecimal brpayRate;

    @Column(name = "BRPAY_CHARGE")
    private Long brpayCharge;

    @Column(name = "YN_TARGET", length = 1)
    private String ynTarget;

    @Column(name = "JISAGONGJE_AMT")
    private Long jisagongjeAmt;

    @Column(name = "PROP_AMT")
    private Long propAmt;

    @Column(name = "RST_AMT")
    private Long rstAmt;

    @Column(name = "SUTOT_AMT")
    private Long sutotAmt;

    @Column(name = "RESP_AMT")
    private Long respAmt;

    @Column(name = "NONRESP_AMT")
    private Long nonrespAmt;

    @Column(name = "YOUNGSU_GBN", length = 20)
    private String youngsuGbn;

    @Column(name = "PAY_METHOD", length = 20)
    private String payMethod;

    @Column(name = "MANAGE_CONTACT", length = 20)
    private String manageContact;

    @Column(name = "SAUP_GBN", length = 10)
    private String saupGbn;

    @Column(name = "URANG_GBN", length = 10)
    private String urangGbn;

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
        private String accyymm;
        private String cdBranch;
        private String noEmp;
        private String isrcorpcd;
        private String contactno;
        private String contractGb;
        private Long seqno;
    }
}