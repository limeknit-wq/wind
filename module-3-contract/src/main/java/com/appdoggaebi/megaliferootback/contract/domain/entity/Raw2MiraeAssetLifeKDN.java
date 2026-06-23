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
@Table(name = "RAW2_미래에셋생명_카드납")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MiraeAssetLifeKDN.Id.class)
public class Raw2MiraeAssetLifeKDN {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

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
    @Column(name = "계약일", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "최종납입년월", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 10)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "카드납수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "할인보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "업적년월_원장", length = 10)
    private String performanceMonth2;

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
        private String recruiterCode;
        private String collectorCode;
        private String contract;
        private String contractStatus;
        private String colUnnamed;
        private String productCode;
        private String productName;
        private Long Commission;
        private Long totalPremium;
        private Long Premium;
        private Long contractManagementCommission;
        private String performanceMonth2;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}