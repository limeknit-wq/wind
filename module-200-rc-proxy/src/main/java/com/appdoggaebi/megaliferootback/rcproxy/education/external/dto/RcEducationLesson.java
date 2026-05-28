package com.appdoggaebi.megaliferootback.rcproxy.education.external.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public record RcEducationLesson(
        Long id,
        Integer sequence,
        String title,
        String duration,
        Boolean preview,
        String videoUrl,
        String muxPlaybackId,
        String muxStatus
) {}
