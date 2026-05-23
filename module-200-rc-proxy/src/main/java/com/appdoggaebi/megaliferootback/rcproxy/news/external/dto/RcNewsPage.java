package com.appdoggaebi.megaliferootback.rcproxy.news.external.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

import java.util.List;

/** Spring Page&lt;NewsListItem&gt; 직렬화 결과 매핑. */
@JsonIgnoreProperties(ignoreUnknown = true)
public record RcNewsPage(
        List<RcNewsListItem> content,
        int totalPages,
        long totalElements,
        int size,
        int number,
        boolean first,
        boolean last,
        int numberOfElements,
        boolean empty
) {
}
