package com.appdoggaebi.megaliferootback.board.domain.response;

import com.appdoggaebi.megaliferootback.board.domain.dto.DtoBoardMenu;
import lombok.Data;

@Data
public class ResponseBoardMenu {

    private String message;
    private boolean result;
    private DtoBoardMenu content;
}
