package com.appdoggaebi.megaliferootback.board.domain.response;

import com.appdoggaebi.megaliferootback.board.domain.dto.DtoBoardPost;
import lombok.Data;

import java.util.List;

@Data
public class ResponseBoardPostPage {

    private String message;
    private boolean result;
    private List<DtoBoardPost> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
