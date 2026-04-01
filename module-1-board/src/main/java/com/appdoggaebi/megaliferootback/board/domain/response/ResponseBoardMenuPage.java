package com.appdoggaebi.megaliferootback.board.domain.response;

import com.appdoggaebi.megaliferootback.board.domain.dto.DtoBoardMenu;
import lombok.Data;

import java.util.List;

@Data
public class ResponseBoardMenuPage {

    private String message;
    private boolean result;
    private List<DtoBoardMenu> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
