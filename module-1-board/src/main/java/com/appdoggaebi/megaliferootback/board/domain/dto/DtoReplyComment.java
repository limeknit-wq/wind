package com.appdoggaebi.megaliferootback.board.domain.dto;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoREPLYCOMMENT;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class DtoReplyComment {

    private Long seq;
    private String boardId;
    private Long idx;
    private Long grpNum;
    private Long grpDepth;
    private Integer grpOrdNo;
    private Long grpParent;
    private String noEmp;
    private String comment;
    private LocalDateTime regdate;
    private LocalDateTime editdate;
    private String nmKorname;
    private Integer delYn;

    public DtoReplyComment(BoREPLYCOMMENT entity) {
        this.seq = entity.getSeq();
        this.boardId = entity.getBoardId();
        this.idx = entity.getIdx();
        this.grpNum = entity.getGrpNum();
        this.grpDepth = entity.getGrpDepth();
        this.grpOrdNo = entity.getGrpOrdNo();
        this.grpParent = entity.getGrpParent();
        this.noEmp = entity.getNoEmp();
        this.comment = entity.getComment();
        this.regdate = entity.getRegdate();
        this.editdate = entity.getEditdate();
        this.nmKorname = entity.getNmKorname();
        this.delYn = entity.getDelYn();
    }
}
