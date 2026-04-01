package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "숫자_결과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SJResult.Id.class)
public class SJResult {

    @jakarta.persistence.Id
    @Column(name = "숫자", length = 255)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "효상", length = 255)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "결과", columnDefinition = "float")
    private Double result;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String colUnnamed2;
        private Double result;
    }
}