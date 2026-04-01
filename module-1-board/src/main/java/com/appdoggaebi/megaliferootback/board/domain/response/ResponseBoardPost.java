package com.appdoggaebi.megaliferootback.board.domain.response;

import com.appdoggaebi.megaliferootback.board.domain.dto.DtoBoardPost;
import lombok.Data;

@Data
public class ResponseBoardPost {

    private String message;
    private boolean result;
    private DtoBoardPost content;
}
