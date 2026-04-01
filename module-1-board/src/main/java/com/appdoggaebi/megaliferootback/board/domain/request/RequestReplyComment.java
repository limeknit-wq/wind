package com.appdoggaebi.megaliferootback.board.domain.request;

import lombok.Data;

@Data
public class RequestReplyComment {

    private String boardId;
    private Long idx;
    private Long grpNum;
    private Long grpDepth;
    private Integer grpOrdNo;
    private Long grpParent;
    private String noEmp;
    private String comment;
    private String nmKorname;
}
