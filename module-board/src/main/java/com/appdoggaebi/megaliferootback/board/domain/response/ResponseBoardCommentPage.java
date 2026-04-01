package com.appdoggaebi.megaliferootback.board.domain.response;

import com.appdoggaebi.megaliferootback.board.domain.dto.DtoBoardComment;
import lombok.Data;

import java.util.List;

@Data
public class ResponseBoardCommentPage {

    private String message;
    private boolean result;
    private List<DtoBoardComment> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
