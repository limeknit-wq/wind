package com.appdoggaebi.megaliferootback.rcproxy.dbstore.external.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * root-common-back DbStoreListItem 미러. 회사 백엔드(megalife)가 사용.
 * 자회사 한글명(buyerCompanyCode)도 그대로 받음.
 */
@JsonIgnoreProperties(ignoreUnknown = true)
public record RcDbStoreItem(
        Long id,
        String dbTypeCode,
        String platformCode,
        String campaignName,
        String name,
        LocalDate birthDate,
        String phone,
        String region,
        String gender,         // MALE/FEMALE/null
        String soldYn,
        String buyerCompanyCode,
        String buyerEmployeeCode,
        Long soldPrice,
        LocalDateTime soldAt,
        LocalDateTime registeredAt
) {}
