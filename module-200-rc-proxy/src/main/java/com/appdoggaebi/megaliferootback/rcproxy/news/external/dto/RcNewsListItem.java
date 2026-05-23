package com.appdoggaebi.megaliferootback.rcproxy.news.external.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

import java.time.LocalDateTime;

/** root-common-back 의 NewsListItem 응답 매핑. */
@JsonIgnoreProperties(ignoreUnknown = true)
public record RcNewsListItem(
        Long id,
        String title,
        String source,
        String keyword,
        String externalUrl,
        String thumbnailUrl,
        LocalDateTime publishedAt,
        LocalDateTime registeredAt
) {
}
