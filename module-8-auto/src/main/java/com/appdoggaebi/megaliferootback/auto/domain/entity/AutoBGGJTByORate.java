package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "자동차비교견적_특별요율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AutoBGGJTByORate.Id.class)
public class AutoBGGJTByORate {

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 20)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "비교견적일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "비교견적번호", length = 5)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "특별요율코드", length = 12)
    private String ByRateCode;

    @Column(name = "속성01", length = 500)
    private String col01;

    @Column(name = "속성02", length = 500)
    private String col02;

    @Column(name = "속성03", length = 500)
    private String col03;

    @Column(name = "속성04", length = 500)
    private String col04;

    @Column(name = "속성05", length = 500)
    private String col05;

    @Column(name = "속성06", length = 500)
    private String col06;

    @Column(name = "속성07", length = 500)
    private String col07;

    @Column(name = "속성08", length = 500)
    private String col08;

    @Column(name = "속성09", length = 500)
    private String col09;

    @Column(name = "속성10", length = 500)
    private String col10;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String vehicleNumber;
        private String DateValue;
        private String Number;
        private String ByRateCode;
    }
}