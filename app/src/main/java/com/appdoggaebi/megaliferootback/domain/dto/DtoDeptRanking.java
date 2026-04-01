package com.appdoggaebi.megaliferootback.domain.dto;

import lombok.Data;

@Data
public class DtoDeptRanking {

    private Integer rank;
    private String deptCode;
    private String deptName;
    private Integer contractCount;
    private Long totalPremium;
}
