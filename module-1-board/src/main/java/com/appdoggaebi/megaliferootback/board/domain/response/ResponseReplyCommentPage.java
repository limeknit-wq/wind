package com.appdoggaebi.megaliferootback.board.domain.response;

import com.appdoggaebi.megaliferootback.board.domain.dto.DtoReplyComment;
import lombok.Data;

import java.util.List;

@Data
public class ResponseReplyCommentPage {

    private String message;
    private boolean result;
    private List<DtoReplyComment> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
