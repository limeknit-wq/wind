package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "HU_PERSON_HIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(HuPERSONHis.Id.class)
public class HuPERSONHis {

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "DT_FROM", length = 6)
    private String dtFrom;

    @jakarta.persistence.Id
    @Column(name = "DT_TO", length = 6)
    private String dtTo;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "DT_CHANGE", length = 8)
    private String dtChange;

    @Column(name = "CHANGEGBN", length = 20)
    private String changegbn;

    @Column(name = "REMARK", length = 200)
    private String remark;

    @Column(name = "CD_DEPT00", length = 10)
    private String cdDept00;

    @Column(name = "CD_DEPT01", length = 10)
    private String cdDept01;

    @Column(name = "CD_DEPT02", length = 10)
    private String cdDept02;

    @Column(name = "CD_DEPT03", length = 10)
    private String cdDept03;

    @Column(name = "CD_DEPT04", length = 10)
    private String cdDept04;

    @Column(name = "CD_DEPT05", length = 10)
    private String cdDept05;

    @Column(name = "CD_DEPT06", length = 10)
    private String cdDept06;

    @Column(name = "CD_DEPT07", length = 10)
    private String cdDept07;

    @Column(name = "CD_DEPT08", length = 10)
    private String cdDept08;

    @Column(name = "CD_DEPT09", length = 10)
    private String cdDept09;

    @Column(name = "CD_DEPT10", length = 10)
    private String cdDept10;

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
        private String dtFrom;
        private String dtTo;
        private Long seqno;
    }
}