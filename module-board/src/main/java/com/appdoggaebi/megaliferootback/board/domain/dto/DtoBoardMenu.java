package com.appdoggaebi.megaliferootback.board.domain.dto;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoBOARDMenu;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class DtoBoardMenu {

    private Long idx;
    private Long parentIDX;
    private Integer parentSEQ;
    private Integer parentLVL;
    private String category;
    private Integer usenotice;
    private Integer gseq;
    private String noticefrom;
    private String noticeto;
    private Integer useimportant;
    private String noEmp;
    private String title;
    private String contents;
    private String readlevel;
    private String orgread;
    private Integer replycount;
    private Integer readcount;
    private Integer filecount;
    private Integer vote;
    private Integer delyn;
    private Integer movegbn;
    private String sndBoardid;
    private String orgBoardid;
    private Long orgIdx;
    private String adminId;
    private Long menuIdx;
    private String movieurl;
    private Integer filedownyn;
    private LocalDateTime regdate;
    private LocalDateTime editdate;

    public DtoBoardMenu(BoBOARDMenu entity) {
        this.idx = entity.getIdx();
        this.parentIDX = entity.getParentIDX();
        this.parentSEQ = entity.getParentSEQ();
        this.parentLVL = entity.getParentLVL();
        this.category = entity.getCategory();
        this.usenotice = entity.getUsenotice();
        this.gseq = entity.getGseq();
        this.noticefrom = entity.getNoticefrom();
        this.noticeto = entity.getNoticeto();
        this.useimportant = entity.getUseimportant();
        this.noEmp = entity.getNoEmp();
        this.title = entity.getTitle();
        this.contents = entity.getContents();
        this.readlevel = entity.getReadlevel();
        this.orgread = entity.getOrgread();
        this.replycount = entity.getReplycount();
        this.readcount = entity.getReadcount();
        this.filecount = entity.getFilecount();
        this.vote = entity.getVote();
        this.delyn = entity.getDelyn();
        this.movegbn = entity.getMovegbn();
        this.sndBoardid = entity.getSndBoardid();
        this.orgBoardid = entity.getOrgBoardid();
        this.orgIdx = entity.getOrgIdx();
        this.adminId = entity.getAdminId();
        this.menuIdx = entity.getMenuIdx();
        this.movieurl = entity.getMovieurl();
        this.filedownyn = entity.getFiledownyn();
        this.regdate = entity.getRegdate();
        this.editdate = entity.getEditdate();
    }
}
