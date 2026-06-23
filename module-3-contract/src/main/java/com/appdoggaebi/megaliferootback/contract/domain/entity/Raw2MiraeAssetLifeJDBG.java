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
@Table(name = "RAW2_미래에셋생명_중도부가")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MiraeAssetLifeJDBG.Id.class)
public class Raw2MiraeAssetLifeJDBG {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 50)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "수금자코드", length = 50)
    private String collectorCode;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "계약일", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "계약월", length = 10)
    private String contract2;

    @jakarta.persistence.Id
    @Column(name = "납입횟수")
    private Integer colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "효율성적")
    private Long Rate;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDateValue;
        private String policyNumber;
        private String recruiterCode;
        private String collectorCode;
        private String contractStatus;
        private String insuranceTypeCode;
        private String contract;
        private String contract2;
        private Integer colUnnamed;
        private Long Rate;
        private Long contractManagementCommission;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}