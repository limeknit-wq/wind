package com.appdoggaebi.megaliferootback.rcproxy.dbstore.external.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

@JsonIgnoreProperties(ignoreUnknown = true)
public record RcDbStoreStockCount(long count) {}
