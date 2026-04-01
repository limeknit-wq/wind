package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "숫자_효상")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SJHS.Id.class)
public class SJHS {

    @jakarta.persistence.Id
    @Column(name = "숫자", length = 255)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "효상", columnDefinition = "float")
    private Double colUnnamed2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private Double colUnnamed2;
    }
}