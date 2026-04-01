package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "자동차비교견적_추가부속품")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AutoBGGJChGBSP.Id.class)
public class AutoBGGJChGBSP {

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
    @Column(name = "부속품코드", length = 12)
    private String Code;

    @Column(name = "부속품금액")
    private Long Amount;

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
        private String Code;
    }
}