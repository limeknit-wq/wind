package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "OG_DEPT_HIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OgDeptHis.Id.class)
public class OgDeptHis {

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT00", length = 10)
    private String cdDept00;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT01", length = 10)
    private String cdDept01;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT02", length = 10)
    private String cdDept02;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT03", length = 10)
    private String cdDept03;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT04", length = 10)
    private String cdDept04;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT05", length = 10)
    private String cdDept05;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT06", length = 10)
    private String cdDept06;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT07", length = 10)
    private String cdDept07;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT08", length = 10)
    private String cdDept08;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT09", length = 10)
    private String cdDept09;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT10", length = 10)
    private String cdDept10;

    @jakarta.persistence.Id
    @Column(name = "DT_FROM", length = 6)
    private String dtFrom;

    @jakarta.persistence.Id
    @Column(name = "DT_TO", length = 6)
    private String dtTo;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Integer seqno;

    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "DT_CHANGE", length = 8)
    private String dtChange;

    @Column(name = "CHANGEGBN", length = 20)
    private String changegbn;

    @Column(name = "REMARK", length = 200)
    private String remark;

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
        private String cdDept00;
        private String cdDept01;
        private String cdDept02;
        private String cdDept03;
        private String cdDept04;
        private String cdDept05;
        private String cdDept06;
        private String cdDept07;
        private String cdDept08;
        private String cdDept09;
        private String cdDept10;
        private String dtFrom;
        private String dtTo;
        private Integer seqno;
    }
}