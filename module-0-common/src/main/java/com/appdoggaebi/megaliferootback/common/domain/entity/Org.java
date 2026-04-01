package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "ORG")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Org.Id.class)
public class Org {

    @jakarta.persistence.Id
    @Column(name = "lvl")
    private Integer lvl;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 50)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "직상점포코드", length = 50)
    private String directStoreCode;

    @jakarta.persistence.Id
    @Column(name = "시작일", length = 8)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일", length = 8)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "점포명", length = 50)
    private String storeName;

    @jakarta.persistence.Id
    @Column(name = "조직구분코드", length = 50)
    private String organizationCategoryCode;

    @jakarta.persistence.Id
    @Column(name = "조직구분명", length = 50)
    private String organizationCategoryName;

    @jakarta.persistence.Id
    @Column(name = "레벨")
    private Integer level;

    @jakarta.persistence.Id
    @Column(name = "사용여부", length = 50)
    private String useYn;

    @jakarta.persistence.Id
    @Column(name = "폐쇄일자", length = 8)
    private String closedDate;

    @jakarta.persistence.Id
    @Column(name = "변경일자", length = 8)
    private String changeDateValue;

    @jakarta.persistence.Id
    @Column(name = "순서1")
    private Long sortOrder1;

    @jakarta.persistence.Id
    @Column(name = "순서2", length = 20)
    private String sortOrder2;

    @jakarta.persistence.Id
    @Column(name = "순서3")
    private Long sortOrder3;

    @jakarta.persistence.Id
    @Column(name = "순서4")
    private Long sortOrder4;

    @jakarta.persistence.Id
    @Column(name = "회사코드", length = 50)
    private String companyCode;

    @jakarta.persistence.Id
    @Column(name = "채널", length = 50)
    private String channel;

    @jakarta.persistence.Id
    @Column(name = "본부", length = 50)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 50)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "팀", length = 50)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "본부명", length = 50)
    private String headquartersName;

    @jakarta.persistence.Id
    @Column(name = "사업단명", length = 50)
    private String businessUnitName;

    @jakarta.persistence.Id
    @Column(name = "지사명", length = 50)
    private String branchName;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 50)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "팀명", length = 50)
    private String teamName;

    @jakarta.persistence.Id
    @Column(name = "점포코드01", length = 50)
    private String storeCode01;

    @jakarta.persistence.Id
    @Column(name = "점포코드02", length = 50)
    private String storeCode02;

    @jakarta.persistence.Id
    @Column(name = "점포코드03", length = 50)
    private String storeCode03;

    @jakarta.persistence.Id
    @Column(name = "점포코드04", length = 50)
    private String storeCode04;

    @jakarta.persistence.Id
    @Column(name = "직상점포명", length = 50)
    private String directStoreName;

    @jakarta.persistence.Id
    @Column(name = "과거조직코드", length = 10)
    private String previousOrganizationCode;

    @jakarta.persistence.Id
    @Column(name = "협회지점번호", length = 10)
    private String associationBranchNumber;

    @jakarta.persistence.Id
    @Column(name = "협회등록지점장명", length = 50)
    private String associationBranchManagerName;

    @jakarta.persistence.Id
    @Column(name = "점포유형", length = 10)
    private String storeType;

    @jakarta.persistence.Id
    @Column(name = "도입점포코드", length = 10)
    private String introductionStoreCode;

    @jakarta.persistence.Id
    @Column(name = "실적포함여부", length = 1)
    private String performance2Yn;

    @jakarta.persistence.Id
    @Column(name = "지사버전정산대상", length = 1)
    private String branchCodeSettlementTarget;

    @jakarta.persistence.Id
    @Column(name = "점포명_단축", length = 50)
    private String storeName2;

    @jakarta.persistence.Id
    @Column(name = "점포영업유무", length = 1)
    private String storeBusinessYn;

    @jakarta.persistence.Id
    @Column(name = "직할여부", length = 1)
    private String directControlYn;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer lvl;
        private String storeCode;
        private String directStoreCode;
        private String startDate;
        private String endDate;
        private String storeName;
        private String organizationCategoryCode;
        private String organizationCategoryName;
        private Integer level;
        private String useYn;
        private String closedDate;
        private String changeDateValue;
        private Long sortOrder1;
        private String sortOrder2;
        private Long sortOrder3;
        private Long sortOrder4;
        private String companyCode;
        private String channel;
        private String headquartersCode;
        private String businessUnitCode;
        private String branchCode;
        private String subBranchCode;
        private String teamCode;
        private String headquartersName;
        private String businessUnitName;
        private String branchName;
        private String subBranchName;
        private String teamName;
        private String storeCode01;
        private String storeCode02;
        private String storeCode03;
        private String storeCode04;
        private String directStoreName;
        private String previousOrganizationCode;
        private String associationBranchNumber;
        private String associationBranchManagerName;
        private String storeType;
        private String introductionStoreCode;
        private String performance2Yn;
        private String branchCodeSettlementTarget;
        private String storeName2;
        private String storeBusinessYn;
        private String directControlYn;
    }
}
