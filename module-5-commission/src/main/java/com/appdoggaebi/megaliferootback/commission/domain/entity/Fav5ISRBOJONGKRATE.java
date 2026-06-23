package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV5_ISRBOJONG_KRATE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5ISRBOJONGKRATE.Id.class)
public class Fav5ISRBOJONGKRATE {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "적용년월시작", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "적용년월종료", length = 6)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "조정율", precision = 10, scale = 4)
    private BigDecimal adjustmentRate;

    @Column(name = "보험사수정율", precision = 10, scale = 4)
    private BigDecimal insuranceCompanyRate;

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
        private Long serialNumber;
        private String storeCode;
        private String colUnnamed;
        private String colUnnamed2;
        private String insuranceCompanyCode;
        private String insuranceTypeCode;
    }
}