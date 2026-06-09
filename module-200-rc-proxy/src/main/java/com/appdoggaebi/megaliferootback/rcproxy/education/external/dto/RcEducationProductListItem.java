package com.appdoggaebi.megaliferootback.rcproxy.education.external.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

import java.util.List;

@JsonIgnoreProperties(ignoreUnknown = true)
public record RcEducationProductListItem(
        Long id,
        String typeCode,
        String title,
        String instructor,
        String summary,
        String thumbnailUrl,
        Long originalPrice,
        Long discountPrice,
        String level,
        Integer totalLessons,
        Integer totalMinutes,
        List<String> tags,
        String bannerUrl,
        String bannerVisible
) {}
