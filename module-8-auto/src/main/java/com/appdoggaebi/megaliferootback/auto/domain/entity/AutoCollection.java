package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "자동차_수납")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AutoCollection.Id.class)
public class AutoCollection {

    @jakarta.persistence.Id
    @Column(name = "계약번호")
    private Long contractNumber;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @Column(name = "수납구분", length = 20)
    private String collectionCategory;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "영수일자", length = 10)
    private String DateValue;

    @Column(name = "분납일자", length = 10)
    private String DateValue2;

    @Column(name = "최고일자", length = 10)
    private String DateValue3;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long contractNumber;
        private Integer installment;
    }
}