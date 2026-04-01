package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "자동차비교견적_결과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AutoBGGJResult.Id.class)
public class AutoBGGJResult {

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
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "총보험료")
    private Long Premium;

    @Column(name = "대인1")
    private Long personalInjury1;

    @Column(name = "대인2")
    private Long personalInjury2;

    @Column(name = "대물배상")
    private Long propertyDamage;

    @Column(name = "자손")
    private Long ownInjury;

    @Column(name = "무보험차")
    private Long uninsured;

    @Column(name = "자차손해")
    private Long ownVehicle;

    @Column(name = "긴급출동")
    private Long colUnnamed;

    @Column(name = "메세지", length = 200)
    private String colUnnamed2;

    @Column(name = "선택여부", length = 1)
    private String Yn;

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
        private Integer seq;
    }
}