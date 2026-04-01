package com.appdoggaebi.megaliferootback.board.domain.request;

import lombok.Data;

@Data
public class RequestBoardPost {

    private Long parentIDX;
    private String category;
    private String title;
    private String contents;
    private String readlevel;
    private String orgread;
    private String noEmp;
    private String movieurl;
}
