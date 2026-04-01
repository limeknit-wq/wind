package com.appdoggaebi.megaliferootback.board.domain.response;

import com.appdoggaebi.megaliferootback.board.domain.dto.DtoBoardComment;
import lombok.Data;

@Data
public class ResponseBoardComment {

    private String message;
    private boolean result;
    private DtoBoardComment content;
}
