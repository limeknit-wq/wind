package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "테스트_슈즈")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(TSTSJ.Id.class)
public class TSTSJ {

    @jakarta.persistence.Id
    @Column(name = "슈즈코드")
    private Long Code;

    @jakarta.persistence.Id
    @Column(name = "슈즈명", length = 100)
    private String Name;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long Code;
        private String Name;
    }
}