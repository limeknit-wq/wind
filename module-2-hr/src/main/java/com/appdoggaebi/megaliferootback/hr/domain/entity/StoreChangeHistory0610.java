package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포변경이력_0610")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreChangeHistory0610.Id.class)
public class StoreChangeHistory0610 {

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "회사코드", length = 10)
    private String companyCode;

    @jakarta.persistence.Id
    @Column(name = "채널", length = 10)
    private String channel;

    @jakarta.persistence.Id
    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 10)
    private String businessUnitCode;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "팀", length = 10)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "점포코드01", length = 10)
    private String storeCode01;

    @jakarta.persistence.Id
    @Column(name = "점포코드02", length = 10)
    private String storeCode02;

    @jakarta.persistence.Id
    @Column(name = "점포코드03", length = 10)
    private String storeCode03;

    @jakarta.persistence.Id
    @Column(name = "점포코드04", length = 10)
    private String storeCode04;

    @jakarta.persistence.Id
    @Column(name = "시작년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "종료년월", length = 6)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @jakarta.persistence.Id
    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "직상점포코드", length = 10)
    private String directStoreCode;

    @Column(name = "점포구분", length = 10)
    private String storeType;

    @Column(name = "점포레벨", length = 10)
    private String store;

    @Column(name = "개편일자", length = 8)
    private String DateValue;

    @Column(name = "개편구분", length = 20)
    private String Category;

    @Column(name = "개편사유", length = 200)
    private String colUnnamed3;

    @Column(name = "순서")
    private Long sortOrder;

    @Column(name = "Mentor사번", length = 10)
    private String mentor;

    @Column(name = "MP사번", length = 10)
    private String mP;

    @Column(name = "EP사번", length = 10)
    private String eP;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String storeCode;
        private String companyCode;
        private String channel;
        private String headquartersCode;
        private String businessUnitCode;
        private String branchCode;
        private String subBranchCode;
        private String teamCode;
        private String storeCode01;
        private String storeCode02;
        private String storeCode03;
        private String storeCode04;
        private String colUnnamed;
        private String colUnnamed2;
        private Integer serialNumber;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
        private String modifyEmployeeCode;
        private LocalDateTime modifyDate;
    }
}