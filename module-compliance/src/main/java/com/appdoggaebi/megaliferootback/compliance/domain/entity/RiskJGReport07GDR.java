package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_정기보고서_07_가동률")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskJGReport07GDR.Id.class)
public class RiskJGReport07GDR {

    @jakarta.persistence.Id
    @Column(name = "기준년도", length = 4)
    private String standardYear;

    @jakarta.persistence.Id
    @Column(name = "기준분기", length = 1)
    private String standard;

    @jakarta.persistence.Id
    @Column(name = "기준월도", length = 6)
    private String standard2;

    @Column(name = "월말등록설계사")
    private Integer Registration;

    @Column(name = "신규등록설계사")
    private Integer Registration2;

    @Column(name = "기준설계사")
    private Integer standard3;

    @Column(name = "비가동설계사")
    private Integer colUnnamed;

    @Column(name = "가동전환설계사")
    private Integer colUnnamed2;

    @Column(name = "설계사가동률", precision = 7, scale = 2)
    private BigDecimal colUnnamed3;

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