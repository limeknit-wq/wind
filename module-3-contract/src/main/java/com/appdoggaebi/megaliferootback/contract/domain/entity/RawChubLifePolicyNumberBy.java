package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "RAW_처브라이프_증번별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawChubLifePolicyNumberBy.Id.class)
public class RawChubLifePolicyNumberBy {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "계약관리자", length = 10)
    private String contractManager;

    @Column(name = "모집사원코드_검증", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "모집사원명_검증", length = 40)
    private String recruitEmployeeName;

    @Column(name = "모집사원점포코드_검증", length = 10)
    private String recruitEmployeeStoreCode;

    @Column(name = "모집사원점포명_검증", length = 100)
    private String recruitEmployeeStoreName;

    @Column(name = "수금사원코드_검증", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "수금사원명_검증", length = 40)
    private String collectionEmployeeName;

    @Column(name = "수금사원점포코드_검증", length = 10)
    private String collectionEmployeeStoreCode;

    @Column(name = "수금사원점포명_검증", length = 100)
    private String collectionEmployeeStoreName;

    @Column(name = "계약구분정보", length = 20)
    private String contractTypeInfo;

    @Column(name = "계약상세정보", length = 100)
    private String contractDetailInfo;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "원장지점코드", length = 20)
    private String SubBranchCode;

    @Column(name = "모집자코드", length = 10)
    private String recruiterCode;

    @Column(name = "모집인명", length = 30)
    private String Name;

    @Column(name = "수금자코드", length = 10)
    private String collectorCode;

    @Column(name = "수금자명", length = 30)
    private String collectorName;

    @Column(name = "증권번호", length = 40)
    private String policyNumber;

    @Column(name = "특약구분", length = 30)
    private String Category;

    @Column(name = "청약일", length = 10)
    private String colUnnamed;

    @Column(name = "성립일", length = 10)
    private String colUnnamed2;

    @Column(name = "상태", length = 30)
    private String status;

    @Column(name = "계약자명", length = 30)
    private String contractorName;

    @Column(name = "주계약", length = 200)
    private String Contract;

    @Column(name = "특약", length = 50)
    private String colUnnamed3;

    @Column(name = "증권별총보험료")
    private Long ByPremium;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @Column(name = "주계약납입기간", length = 10)
    private String Contract2;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "승환구분", length = 10)
    private String Category2;

    @Column(name = "승환비율")
    private Long Rate;

    @Column(name = "감액여부", length = 10)
    private String Yn;

    @Column(name = "PC")
    private Long pc;

    @Column(name = "성적PC")
    private Long PC;

    @Column(name = "LPC")
    private Long lpc;

    @Column(name = "RPC")
    private Long rpc;

    @Column(name = "NPC")
    private Long npc;

    @Column(name = "GrossCommission")
    private Long grossCommission;

    @Column(name = "PnPBonus")
    private Long pnPBonus;

    @Column(name = "OA")
    private Long oa;

    @Column(name = "수수료총계")
    private Long commission;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String storeCode;
        private Long serialNumber;
    }
}