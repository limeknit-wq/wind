package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.Dto1_InsuranceRanking;
import lombok.Data;

import java.util.List;

@Data
public class ResponseInsuranceRankingPage {

    private String message;
    private boolean result;
    private List<Dto1_InsuranceRanking> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;

    // 조직별/인별 순위 (생보/손보 분리)
    private List<Dto1_InsuranceRanking.OrgRanking> lifeOrgRanking;
    private List<Dto1_InsuranceRanking.PersonRanking> lifePersonRanking;
    private List<Dto1_InsuranceRanking.OrgRanking> nonLifeOrgRanking;
    private List<Dto1_InsuranceRanking.PersonRanking> nonLifePersonRanking;
}
