package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "자동차_추가부속품")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AutoChGBSP.Id.class)
public class AutoChGBSP {

    @jakarta.persistence.Id
    @Column(name = "계약번호")
    private Long contractNumber;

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
        private Long contractNumber;
        private String Code;
    }
}