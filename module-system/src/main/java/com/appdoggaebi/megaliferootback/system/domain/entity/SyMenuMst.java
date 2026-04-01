package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_MENU_MST")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyMenuMst {

    @Id
    @Column(name = "CD_PROGRAM", length = 15)
    private String cdProgram;

    @Column(name = "NM_PROGRAM", length = 100)
    private String nmProgram;

    @Column(name = "CD_PARENT", length = 15)
    private String cdParent;

    @Column(name = "NO_LEVEL")
    private Long noLevel;

    @Column(name = "CD_PROGRAMGBN", length = 50)
    private String cdProgramgbn;

    @Column(name = "YN_USE", length = 1)
    private String ynUse;

    @Column(name = "URL", length = 300)
    private String url;

    @Column(name = "BOARD_ID", length = 8)
    private String boardId;

    @Column(name = "NO_DISPLAY")
    private Long noDisplay;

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

    @Column(name = "BTN_NAM_01", length = 50)
    private String btnNam01;

    @Column(name = "BTN_YN_01", length = 1)
    private String btnYn01;

    @Column(name = "BTN_NAM_02", length = 50)
    private String btnNam02;

    @Column(name = "BTN_YN_02", length = 1)
    private String btnYn02;

    @Column(name = "BTN_NAM_03", length = 50)
    private String btnNam03;

    @Column(name = "BTN_YN_03", length = 1)
    private String btnYn03;

    @Column(name = "BTN_NAM_04", length = 50)
    private String btnNam04;

    @Column(name = "BTN_YN_04", length = 1)
    private String btnYn04;

    @Column(name = "BTN_NAM_05", length = 50)
    private String btnNam05;

    @Column(name = "BTN_YN_05", length = 1)
    private String btnYn05;

    @Column(name = "BTN_NAM_06", length = 50)
    private String btnNam06;

    @Column(name = "BTN_YN_06", length = 1)
    private String btnYn06;

    @Column(name = "BTN_NAM_07", length = 50)
    private String btnNam07;

    @Column(name = "BTN_YN_07", length = 1)
    private String btnYn07;

    @Column(name = "BTN_NAM_08", length = 50)
    private String btnNam08;

    @Column(name = "BTN_YN_08", length = 1)
    private String btnYn08;

    @Column(name = "BTN_NAM_09", length = 50)
    private String btnNam09;

    @Column(name = "BTN_YN_09", length = 1)
    private String btnYn09;

    @Column(name = "BTN_NAM_10", length = 50)
    private String btnNam10;

    @Column(name = "BTN_YN_10", length = 1)
    private String btnYn10;

    @Column(name = "BTN_NAM_11", length = 50)
    private String btnNam11;

    @Column(name = "BTN_YN_11", length = 1)
    private String btnYn11;

    @Column(name = "BTN_NAM_12", length = 50)
    private String btnNam12;

    @Column(name = "BTN_YN_12", length = 1)
    private String btnYn12;

    @Column(name = "BTN_NAM_13", length = 50)
    private String btnNam13;

    @Column(name = "BTN_YN_13", length = 1)
    private String btnYn13;

    @Column(name = "BTN_NAM_14", length = 50)
    private String btnNam14;

    @Column(name = "BTN_YN_14", length = 1)
    private String btnYn14;

    @Column(name = "BTN_NAM_15", length = 50)
    private String btnNam15;

    @Column(name = "BTN_YN_15", length = 1)
    private String btnYn15;

    @Column(name = "BTN_NAM_16", length = 50)
    private String btnNam16;

    @Column(name = "BTN_YN_16", length = 1)
    private String btnYn16;

    @Column(name = "BTN_NAM_17", length = 50)
    private String btnNam17;

    @Column(name = "BTN_YN_17", length = 1)
    private String btnYn17;

    @Column(name = "BTN_NAM_18", length = 50)
    private String btnNam18;

    @Column(name = "BTN_YN_18", length = 1)
    private String btnYn18;

    @Column(name = "BTN_NAM_19", length = 50)
    private String btnNam19;

    @Column(name = "BTN_YN_19", length = 1)
    private String btnYn19;

    @Column(name = "BTN_NAM_20", length = 50)
    private String btnNam20;

    @Column(name = "BTN_YN_20", length = 1)
    private String btnYn20;

    @Column(name = "MENU_BOLD", length = 1)
    private String menuBold;

    @Column(name = "MENU_BOLD_COLOR", length = 50)
    private String menuBoldColor;

    @Column(name = "MENU_IDX")
    private Long menuIdx;

    @Column(name = "OLD_CD_PROGRAM", length = 15)
    private String oldCdProgram;

    @Column(name = "REG_NOEMP", length = 10)
    private String regNoemp;

    @Column(name = "REG_DATE")
    private LocalDateTime regDate;

    @Column(name = "EDT_NOEMP", length = 10)
    private String edtNoemp;

    @Column(name = "EDT_DATE")
    private LocalDateTime edtDate;

}