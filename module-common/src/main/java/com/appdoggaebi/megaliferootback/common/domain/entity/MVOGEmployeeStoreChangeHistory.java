package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "MV이관_사원점포변경이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MVOGEmployeeStoreChangeHistory.Id.class)
public class MVOGEmployeeStoreChangeHistory {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "시작년월", length = 8)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "종료년월", length = 8)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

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

    @Column(name = "변경일자", length = 8)
    private String changeDateValue;

    @Column(name = "변경구분", length = 20)
    private String changeType;

    @Column(name = "변경사유", length = 200)
    private String change;

    @Column(name = "회사코드", length = 10)
    private String companyCode;

    @Column(name = "채널", length = 10)
    private String channel;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "사업단", length = 10)
    private String businessUnitCode;

    @Column(name = "지사", length = 10)
    private String branchCode;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "팀", length = 10)
    private String teamCode;

    @Column(name = "점포코드01", length = 10)
    private String storeCode01;

    @Column(name = "점포코드02", length = 10)
    private String storeCode02;

    @Column(name = "점포코드03", length = 10)
    private String storeCode03;

    @Column(name = "점포코드04", length = 10)
    private String storeCode04;

    @Column(name = "직상점포코드", length = 10)
    private String directStoreCode;

    @Column(name = "멘토사원코드", length = 10)
    private String mentorEmployeeCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String colUnnamed;
        private String colUnnamed2;
        private Long serialNumber;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
        private String modifyEmployeeCode;
        private LocalDateTime modifyDate;
    }
}