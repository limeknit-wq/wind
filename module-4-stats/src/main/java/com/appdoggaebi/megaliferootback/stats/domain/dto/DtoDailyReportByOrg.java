package com.appdoggaebi.megaliferootback.stats.domain.dto;

import lombok.Data;

@Data
public class DtoDailyReportByOrg {

    // 조직 계층
    private String businessUnit;
    private String headquarters;
    private String branch;
    private String center;
    private String team;
    private Integer headCount;

    // 계층 레벨 (1=사업단합계, 2=본부, 3=지점, 4=센터, 5=팀, 10=FC사원)
    private Integer storeLevel;
    private String storeCode;
    private String storeName;

    // FC 사원 정보 (storeLevel=10일 때 사용)
    private String employeeCode;
    private String employeeName;

    // 전체
    private Integer totalCount;
    private Long totalMonthlyPremium;
    private Long totalPremium;
    private Long totalConverted;
    private Long totalAdjusted;

    // 보장
    private Integer protectionCount;
    private Long protectionMonthlyPremium;
    private Long protectionPremium;

    // 저축
    private Integer savingsCount;
    private Long savingsMonthlyPremium;
    private Long savingsPremium;

    // 장기
    private Integer longTermCount;
    private Long longTermMonthlyPremium;
    private Long longTermPremium;

    // 일반
    private Integer generalCount;
    private Long generalMonthlyPremium;
    private Long generalPremium;

    // 기타
    private Integer etcCount;
    private Long etcMonthlyPremium;
    private Long etcPremium;
}
