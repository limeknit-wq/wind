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

@Entity
@Table(name = "RAW2_처브라이프생명_파트너쉽보너스")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ChubLifeSNamePTNSBNS.Id.class)
public class Raw2ChubLifeSNamePTNSBNS {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집인코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "수금인코드", length = 50)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "순번", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "제휴사", length = 10)
    private String partnerCompany;

    @jakarta.persistence.Id
    @Column(name = "Agent", length = 10)
    private String agent;

    @jakarta.persistence.Id
    @Column(name = "성명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "특약", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "상태코드", length = 10)
    private String statusCode;

    @jakarta.persistence.Id
    @Column(name = "청약일", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "신계약")
    private Long Contract;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "신계약MIP")
    private Long ContractMIP;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 20)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "환산MIP")
    private Long conversionMIP;

    @jakarta.persistence.Id
    @Column(name = "성적PC")
    private Long PC;

    @jakarta.persistence.Id
    @Column(name = "LPC")
    private Long lpc;

    @jakarta.persistence.Id
    @Column(name = "RPC")
    private Long rpc;

    @jakarta.persistence.Id
    @Column(name = "NPC")
    private Long npc;

    @jakarta.persistence.Id
    @Column(name = "상태구분", length = 20)
    private String statusType;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String Code;
        private String Code2;
        private String colUnnamed;
        private String partnerCompany;
        private String agent;
        private String Name;
        private String colUnnamed2;
        private String statusCode;
        private String colUnnamed3;
        private Long Contract;
        private Long premium;
        private Long ContractMIP;
        private String productType;
        private Long conversionMIP;
        private Long PC;
        private Long lpc;
        private Long rpc;
        private Long npc;
        private String statusType;
        private String businessUnitCode;
    }
}