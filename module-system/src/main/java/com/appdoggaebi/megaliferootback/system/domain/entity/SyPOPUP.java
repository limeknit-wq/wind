package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_POPUP")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyPOPUP {

    @Id
    @Column(name = "NSEQNO")
    private Long nseqno;

    @Column(name = "REG_CD_DEPT", length = 10)
    private String regCdDept;

    @Column(name = "CD_DEPT", length = 300)
    private String cdDept;

    @Column(name = "TITLE", length = 100)
    private String title;

    @Column(name = "EXPIRY_DT_FROM", length = 8)
    private String expiryDtFrom;

    @Column(name = "EXPIRY_DT_TO", length = 8)
    private String expiryDtTo;

    @Column(name = "OPEN_WIDTH")
    private Integer openWidth;

    @Column(name = "OPEN_HEIGHT")
    private Integer openHeight;

    @Column(name = "OPEN_TOP")
    private Integer openTop;

    @Column(name = "OPEN_LEFT")
    private Integer openLeft;

    @Column(name = "BBS_NO", length = 10)
    private String bbsNo;

    @Column(name = "LINK_NO")
    private Long linkNo;

    @Column(name = "OPEN_TYPE", length = 10)
    private String openType;

    @Column(name = "POPUP_TYPE", length = 10)
    private String popupType;

    @Column(name = "POPUP_PATH", length = 200)
    private String popupPath;

    @Column(name = "CON", columnDefinition = "nvarchar(max)")
    private String con;

    @Column(name = "NO_SORT")
    private Integer noSort;

    @Column(name = "USEYN", length = 2)
    private String useyn;

    @Column(name = "X_COOR")
    private Integer xCoor;

    @Column(name = "Y_COOR")
    private Integer yCoor;

    @Column(name = "X_COOR2")
    private Integer xCoor2;

    @Column(name = "Y_COOR2")
    private Integer yCoor2;

    @Column(name = "BTNADDR", length = 200)
    private String btnaddr;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}