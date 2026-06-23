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
@Table(name = "RAW2_미래에셋생명_수익퇴직")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MiraeAssetLifeSOTJ.Id.class)
public class Raw2MiraeAssetLifeSOTJ {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "수금자코드", length = 50)
    private String collectorCode;

    @jakarta.persistence.Id
    @Column(name = "수익증권")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "신탁")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "퇴직연금")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "퇴직보험")
    private Long Insurance;

    @jakarta.persistence.Id
    @Column(name = "위촉일", length = 10)
    private String commission2;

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
        private String collectorCode;
        private Long colUnnamed;
        private Long colUnnamed2;
        private Long colUnnamed3;
        private Long Insurance;
        private String commission2;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}