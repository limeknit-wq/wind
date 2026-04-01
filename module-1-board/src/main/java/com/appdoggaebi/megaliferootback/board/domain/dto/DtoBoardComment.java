package com.appdoggaebi.megaliferootback.board.domain.dto;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoBOARDCOMMENT;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class DtoBoardComment {

    private Long seq;
    private String boardId;
    private Long idx;
    private String noEmp;
    private String ipReg;
    private LocalDateTime regdate;
    private String comment;

    public DtoBoardComment(BoBOARDCOMMENT entity) {
        this.seq = entity.getSeq();
        this.boardId = entity.getBoardId();
        this.idx = entity.getIdx();
        this.noEmp = entity.getNoEmp();
        this.ipReg = entity.getIpReg();
        this.regdate = entity.getRegdate();
        this.comment = entity.getComment();
    }
}
