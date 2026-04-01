package com.appdoggaebi.megaliferootback.board.domain.response;

import com.appdoggaebi.megaliferootback.board.domain.dto.DtoReplyComment;
import lombok.Data;

@Data
public class ResponseReplyComment {

    private String message;
    private boolean result;
    private DtoReplyComment content;
}
