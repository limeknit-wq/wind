package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreChangeHistory;
import lombok.Data;

@Data
public class Dto1_StoreChangeHistory {
    private String storeCode;
    private String reorganizationDate;     // 개편일자
    private String reorganizationReason;   // 개편사유
    private String startYearMonth;         // 시작년월
    private String endYearMonth;           // 종료년월
    private String orgNameHistory;         // 조직명(변경이력) — 사업단명/본부명/지점명 조합

    // 조직코드 (enrichment용) — MegaNet ds_org_his: 사업단/본부/지사/지점/센터/팀
    private String businessUnitCode;
    private String headquartersCode;
    private String branchCode;         // 지사
    private String subBranchCode;      // 지점
    private String centerCode;         // 센터 (storeCode01)
    private String teamCode;

    // enrichment 결과
    private String businessUnitName;
    private String headquartersName;
    private String branchName;
    private String subBranchName;
    private String centerName;
    private String teamName;
    private String registerEmployeeName;   // 작업사원명

    public Dto1_StoreChangeHistory(StoreChangeHistory entity) {
        this.storeCode = entity.getStoreCode();
        this.reorganizationDate = entity.getDateValue();
        this.reorganizationReason = entity.getColUnnamed3();
        this.startYearMonth = entity.getColUnnamed();
        this.endYearMonth = entity.getColUnnamed2();
        this.businessUnitCode = entity.getBusinessUnitCode();
        this.headquartersCode = entity.getHeadquartersCode();
        this.branchCode = entity.getBranchCode();
        this.subBranchCode = entity.getSubBranchCode();
        this.centerCode = entity.getStoreCode01();
        this.teamCode = entity.getTeamCode();
    }

    /** 사업단명/본부명/지사명/지점명/센터명/팀명 조합으로 orgNameHistory 생성 */
    public void buildOrgNameHistory() {
        StringBuilder sb = new StringBuilder();
        String[] names = { businessUnitName, headquartersName, branchName, subBranchName, centerName, teamName };
        for (String name : names) {
            if (name != null && !name.isBlank()) {
                if (!sb.isEmpty()) sb.append("/");
                sb.append(name);
            }
        }
        this.orgNameHistory = sb.toString();
    }
}
