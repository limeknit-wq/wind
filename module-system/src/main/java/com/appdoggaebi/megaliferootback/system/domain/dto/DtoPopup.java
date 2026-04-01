package com.appdoggaebi.megaliferootback.system.domain.dto;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyPOPUP;
import lombok.Data;

@Data
public class DtoPopup {

    private Long nseqno;
    private String regCdDept;
    private String cdDept;
    private String title;
    private String expiryDtFrom;
    private String expiryDtTo;
    private Integer openWidth;
    private Integer openHeight;
    private Integer openTop;
    private Integer openLeft;
    private String bbsNo;
    private Long linkNo;
    private String openType;
    private String popupType;
    private String popupPath;
    private String con;
    private Integer noSort;
    private String useyn;
    private Integer xCoor;
    private Integer yCoor;
    private Integer xCoor2;
    private Integer yCoor2;
    private String btnaddr;

    public DtoPopup(SyPOPUP entity) {
        this.nseqno = entity.getNseqno();
        this.regCdDept = entity.getRegCdDept();
        this.cdDept = entity.getCdDept();
        this.title = entity.getTitle();
        this.expiryDtFrom = entity.getExpiryDtFrom();
        this.expiryDtTo = entity.getExpiryDtTo();
        this.openWidth = entity.getOpenWidth();
        this.openHeight = entity.getOpenHeight();
        this.openTop = entity.getOpenTop();
        this.openLeft = entity.getOpenLeft();
        this.bbsNo = entity.getBbsNo();
        this.linkNo = entity.getLinkNo();
        this.openType = entity.getOpenType();
        this.popupType = entity.getPopupType();
        this.popupPath = entity.getPopupPath();
        this.con = entity.getCon();
        this.noSort = entity.getNoSort();
        this.useyn = entity.getUseyn();
        this.xCoor = entity.getXCoor();
        this.yCoor = entity.getYCoor();
        this.xCoor2 = entity.getXCoor2();
        this.yCoor2 = entity.getYCoor2();
        this.btnaddr = entity.getBtnaddr();
    }
}
