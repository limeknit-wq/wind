package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_설문결과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SySMResult.Id.class)
public class SySMResult {

    @jakarta.persistence.Id
    @Column(name = "대분류")
    private Integer Classification;

    @jakarta.persistence.Id
    @Column(name = "중분류")
    private Integer Classification2;

    @jakarta.persistence.Id
    @Column(name = "소분류")
    private Integer Classification3;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "답변", length = 500)
    private String colUnnamed;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer Classification;
        private Integer Classification2;
        private Integer Classification3;
        private Long serialNumber;
    }
}