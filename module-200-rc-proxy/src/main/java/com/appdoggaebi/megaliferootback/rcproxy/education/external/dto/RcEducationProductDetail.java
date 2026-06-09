package com.appdoggaebi.megaliferootback.rcproxy.education.external.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@JsonIgnoreProperties(ignoreUnknown = true)
public record RcEducationProductDetail(
        Long id,
        String typeCode,
        String title,
        String instructor,
        String instructorDetail,
        String summary,
        String description,
        String thumbnailUrl,
        Long originalPrice,
        Long discountPrice,
        Integer totalLessons,
        Integer totalMinutes,
        Integer accessDays,
        String level,
        LocalDate publishedAt,
        String recommendedFor,
        String features,
        List<String> tags,
        String bannerUrl,
        String bannerVisible,
        String activeYn,
        LocalDateTime registeredAt,
        LocalDateTime modifiedAt,
        List<RcEducationLesson> lessons
) {}
