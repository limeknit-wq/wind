package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "하나생명_등록지점코드_현황_230607")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(HanaLifeRegistrationSubBranchCodeStatus2230607.Id.class)
public class HanaLifeRegistrationSubBranchCodeStatus2230607 {

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 255)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "조직명", length = 255)
    private String organizationName;

    @jakarta.persistence.Id
    @Column(name = "사업단명", length = 255)
    private String businessUnitName;

    @jakarta.persistence.Id
    @Column(name = "사업단코드", length = 255)
    private String businessUnitCode2;

    @jakarta.persistence.Id
    @Column(name = "본부명", length = 255)
    private String headquartersName;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 255)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 255)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 255)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "하나생명지점코드", length = 255)
    private String NameSubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "협회지점번호", length = 50)
    private String SubBranchCodeNumber;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String storeCode;
        private String organizationName;
        private String businessUnitName;
        private String businessUnitCode2;
        private String headquartersName;
        private String headquartersCode;
        private String subBranchName;
        private String subBranchCode;
        private String NameSubBranchCode;
        private String SubBranchCodeNumber;
    }
}