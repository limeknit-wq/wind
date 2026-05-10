package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoInsuranceRanking;
import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoOrgRanking;
import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoPersonRanking;
import lombok.Data;

import java.util.List;

@Data
public class ResponseInsuranceRankingPage {

    private String message;
    private boolean result;
    private List<DtoInsuranceRanking> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;

    // 조직별/인별 순위 (생보/손보 분리)
    private List<DtoOrgRanking> lifeOrgRanking;
    private List<DtoPersonRanking> lifePersonRanking;
    private List<DtoOrgRanking> nonLifeOrgRanking;
    private List<DtoPersonRanking> nonLifePersonRanking;
}
