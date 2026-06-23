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
@Table(name = "RAW2_미래에셋생명_인센티브")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MiraeAssetLifeOSTB.Id.class)
public class Raw2MiraeAssetLifeOSTB {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "수금코드", length = 50)
    private String Code2;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Long paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "청약일", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "입금보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "응당월", length = 10)
    private String CurrentMonth;

    @jakarta.persistence.Id
    @Column(name = "발생커미션")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "ISI")
    private Long isi;

    @jakarta.persistence.Id
    @Column(name = "ISI추가")
    private Long iSI;

    @jakarta.persistence.Id
    @Column(name = "LI")
    private Long li;

    @jakarta.persistence.Id
    @Column(name = "LI추가")
    private Long lI;

    @jakarta.persistence.Id
    @Column(name = "GAI")
    private Long gai;

    @jakarta.persistence.Id
    @Column(name = "GAI추가")
    private Long gAI;

    @jakarta.persistence.Id
    @Column(name = "PB")
    private Long pb;

    @jakarta.persistence.Id
    @Column(name = "PB추가")
    private Long pB;

    @jakarta.persistence.Id
    @Column(name = "OVAB")
    private Long ovab;

    @jakarta.persistence.Id
    @Column(name = "OVAB추가")
    private Long oVAB;

    @jakarta.persistence.Id
    @Column(name = "OA")
    private Long oa;

    @jakarta.persistence.Id
    @Column(name = "OA추가")
    private Long oA;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 50)
    private String status;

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
        private String performanceMonth;
        private String policyNumber;
        private String Code;
        private String Code2;
        private String productName;
        private Long paymentInstallment;
        private String colUnnamed;
        private String colUnnamed2;
        private Long Premium;
        private String CurrentMonth;
        private Long colUnnamed3;
        private Long isi;
        private Long iSI;
        private Long li;
        private Long lI;
        private Long gai;
        private Long gAI;
        private Long pb;
        private Long pB;
        private Long ovab;
        private Long oVAB;
        private Long oa;
        private Long oA;
        private String status;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}