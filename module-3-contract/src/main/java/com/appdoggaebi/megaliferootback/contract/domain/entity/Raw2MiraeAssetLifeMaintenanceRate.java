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
@Table(name = "RAW2_미래에셋생명_유지율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MiraeAssetLifeMaintenanceRate.Id.class)
public class Raw2MiraeAssetLifeMaintenanceRate {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증서번호", length = 50)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "구성원코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "구성원명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "모집효율성적")
    private Long Rate;

    @jakarta.persistence.Id
    @Column(name = "유지효율성적")
    private Long maintenanceRate;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String Number;
        private String Code;
        private String Name;
        private Long Rate;
        private Long maintenanceRate;
        private String contractStatus;
        private String businessUnitCode;
        private String contractDate;
        private Long premium;
    }
}