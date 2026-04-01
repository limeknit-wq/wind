package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "명단")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(NameD.Id.class)
public class NameD {

    @jakarta.persistence.Id
    @Column(name = "사번", length = 255)
    private String 사번;

    @jakarta.persistence.Id
    @Column(name = "이름", length = 255)
    private String 이름;

    @jakarta.persistence.Id
    @Column(name = "생보_협회등록일", length = 255)
    private String 생보_협회Registration일;

    @jakarta.persistence.Id
    @Column(name = "생보_협회말소일", length = 255)
    private String 생보_협회말소일;

    @jakarta.persistence.Id
    @Column(name = "손보_협회등록일", length = 255)
    private String 손보_협회Registration일;

    @jakarta.persistence.Id
    @Column(name = "손보_협회말소일", length = 255)
    private String 손보_협회말소일;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String 사번;
        private String 이름;
        private String 생보_협회Registration일;
        private String 생보_협회말소일;
        private String 손보_협회Registration일;
        private String 손보_협회말소일;
    }
}