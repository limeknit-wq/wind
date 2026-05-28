package com.appdoggaebi.megaliferootback.rcproxy.education.external.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public record RcEducationType(String code, String label, Integer sortOrder, String activeYn) {}
