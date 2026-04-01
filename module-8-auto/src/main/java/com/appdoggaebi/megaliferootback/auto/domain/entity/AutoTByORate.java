package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "자동차_특별요율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AutoTByORate.Id.class)
public class AutoTByORate {

    @jakarta.persistence.Id
    @Column(name = "계약번호")
    private Long contractNumber;

    @jakarta.persistence.Id
    @Column(name = "특별요율코드", length = 12)
    private String ByRateCode;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long contractNumber;
        private String ByRateCode;
    }
}