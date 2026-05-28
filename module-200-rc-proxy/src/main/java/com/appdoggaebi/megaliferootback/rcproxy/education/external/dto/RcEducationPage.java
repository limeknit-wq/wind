package com.appdoggaebi.megaliferootback.rcproxy.education.external.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

import java.util.List;

/** Spring Page&lt;T&gt; JSON 매핑 — 카탈로그 list 응답. */
@JsonIgnoreProperties(ignoreUnknown = true)
public record RcEducationPage(
        List<RcEducationProductListItem> content,
        int totalPages,
        long totalElements,
        int number,
        int size
) {}
