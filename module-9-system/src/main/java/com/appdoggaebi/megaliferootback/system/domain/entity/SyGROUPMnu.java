package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_GROUP_MNU")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyGROUPMnu.Id.class)
public class SyGROUPMnu {

    @jakarta.persistence.Id
    @Column(name = "CD_AUTHORITY", length = 10)
    private String cdAuthority;

    @jakarta.persistence.Id
    @Column(name = "CD_PROGRAM", length = 15)
    private String cdProgram;

    @Column(name = "YN_USE", length = 1)
    private String ynUse;

    @Column(name = "BTN_SAVE", length = 1)
    private String btnSave;

    @Column(name = "BTN_NEW", length = 1)
    private String btnNew;

    @Column(name = "BTN_DEL", length = 1)
    private String btnDel;

    @Column(name = "BTN_VIEW", length = 1)
    private String btnView;

    @Column(name = "BTN_PRT", length = 1)
    private String btnPrt;

    @Column(name = "BTN_EXCEL", length = 1)
    private String btnExcel;

    @Column(name = "BTN_YN_01", length = 1)
    private String btnYn01;

    @Column(name = "BTN_YN_02", length = 1)
    private String btnYn02;

    @Column(name = "BTN_YN_03", length = 1)
    private String btnYn03;

    @Column(name = "BTN_YN_04", length = 1)
    private String btnYn04;

    @Column(name = "BTN_YN_05", length = 1)
    private String btnYn05;

    @Column(name = "BTN_YN_06", length = 1)
    private String btnYn06;

    @Column(name = "BTN_YN_07", length = 1)
    private String btnYn07;

    @Column(name = "BTN_YN_08", length = 1)
    private String btnYn08;

    @Column(name = "BTN_YN_09", length = 1)
    private String btnYn09;

    @Column(name = "BTN_YN_10", length = 1)
    private String btnYn10;

    @Column(name = "BTN_YN_11", length = 1)
    private String btnYn11;

    @Column(name = "BTN_YN_12", length = 1)
    private String btnYn12;

    @Column(name = "BTN_YN_13", length = 1)
    private String btnYn13;

    @Column(name = "BTN_YN_14", length = 1)
    private String btnYn14;

    @Column(name = "BTN_YN_15", length = 1)
    private String btnYn15;

    @Column(name = "BTN_YN_16", length = 1)
    private String btnYn16;

    @Column(name = "BTN_YN_17", length = 1)
    private String btnYn17;

    @Column(name = "BTN_YN_18", length = 1)
    private String btnYn18;

    @Column(name = "BTN_YN_19", length = 1)
    private String btnYn19;

    @Column(name = "BTN_YN_20", length = 1)
    private String btnYn20;

    @Column(name = "REG_NOEMP", length = 10)
    private String regNoemp;

    @Column(name = "REG_DATE")
    private LocalDateTime regDate;

    @Column(name = "EDT_NOEMP", length = 10)
    private String edtNoemp;

    @Column(name = "EDT_DATE")
    private LocalDateTime edtDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String cdAuthority;
        private String cdProgram;
    }
}