package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_정기보고서_06_정착률")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskJGReport06JChR.Id.class)
public class RiskJGReport06JChR {

    @jakarta.persistence.Id
    @Column(name = "기준년도", length = 4)
    private String standardYear;

    @jakarta.persistence.Id
    @Column(name = "기준분기", length = 1)
    private String standard;

    @jakarta.persistence.Id
    @Column(name = "기준월도", length = 6)
    private String standard2;

    @Column(name = "전년동월설계사")
    private Integer colUnnamed;

    @Column(name = "등록중인설계사")
    private Integer registration;

    @Column(name = "정착등록설계사")
    private Integer registrationAlt;

    @Column(name = "정착률", precision = 7, scale = 2)
    private BigDecimal colUnnamed2;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String standardYear;
        private String standard;
        private String standard2;
    }
}