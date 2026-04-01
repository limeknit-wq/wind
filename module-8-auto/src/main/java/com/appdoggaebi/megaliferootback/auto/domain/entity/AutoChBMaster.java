package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "자동차_채번마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AutoChBMaster.Id.class)
public class AutoChBMaster {

    @jakarta.persistence.Id
    @Column(name = "업무구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "시작문자", length = 10)
    private String Sms;

    @Column(name = "번호", length = 20)
    private String number;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String Category;
        private String Sms;
    }
}