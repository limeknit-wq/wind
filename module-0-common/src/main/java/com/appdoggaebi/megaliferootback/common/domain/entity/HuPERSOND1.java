package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "HU_PERSOND1")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(HuPERSOND1.Id.class)
public class HuPERSOND1 {

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "DT_REQUEST_IN", length = 8)
    private String dtRequestIn;

    @Column(name = "DT_REQUEST_OUT", length = 8)
    private String dtRequestOut;

    @Column(name = "DT_REGIST_KLIA", length = 8)
    private String dtRegistKlia;

    @Column(name = "DT_CANCEL_KLIA", length = 8)
    private String dtCancelKlia;

    @Column(name = "DT_REGIST_KNIA", length = 8)
    private String dtRegistKnia;

    @Column(name = "DT_CANCEL_KNIA", length = 8)
    private String dtCancelKnia;

    @Column(name = "NO_CI_QUALIFY", length = 32)
    private String noCiQualify;

    @Column(name = "DT_CI_QUALIFY", length = 8)
    private String dtCiQualify;

    @Column(name = "NM_ETC_QUALIFY", length = 32)
    private String nmEtcQualify;

    @Column(name = "DT_ETC_QUALIFY", length = 8)
    private String dtEtcQualify;

    @Column(name = "DT_CERTJOIN", length = 8)
    private String dtCertjoin;

    @Column(name = "DT_CERTEXPIRE", length = 8)
    private String dtCertexpire;

    @Column(name = "DT_APPOINTED", length = 32)
    private String dtAppointed;

    @Column(name = "DT_REGIST_KLIA_EDU_S", length = 8)
    private String dtRegistKliaEduS;

    @Column(name = "DT_REGIST_KLIA_EDU_E", length = 8)
    private String dtRegistKliaEduE;

    @Column(name = "DT_REGIST_KNIA_EDU_S", length = 8)
    private String dtRegistKniaEduS;

    @Column(name = "DT_REGIST_KNIA_EDU_E", length = 8)
    private String dtRegistKniaEduE;

    @Column(name = "YN_KLIA_EDU", length = 1)
    private String ynKliaEdu;

    @Column(name = "YN_KNIA_EDU", length = 1)
    private String ynKniaEdu;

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
        private String noEmp;
        private Long seqno;
    }
}