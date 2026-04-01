package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "aa")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Aa.Id.class)
public class Aa {

    @jakarta.persistence.Id
    @Column(name = "aaa", length = 50)
    private String aaa;

    @jakarta.persistence.Id
    @Column(name = "ddd", length = 10)
    private String ddd;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String aaa;
        private String ddd;
    }
}