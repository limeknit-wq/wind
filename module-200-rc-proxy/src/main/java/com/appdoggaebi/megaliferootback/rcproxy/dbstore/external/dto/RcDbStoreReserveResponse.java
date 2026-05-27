package com.appdoggaebi.megaliferootback.rcproxy.dbstore.external.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

import java.util.List;

@JsonIgnoreProperties(ignoreUnknown = true)
public record RcDbStoreReserveResponse(
        List<RcDbStoreItem> items,
        int reservedCount
) {}
