package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "적립등급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class AccumulationDG {

    @Id
    @Column(name = "적립등급")
    private Integer accumulationGrade;

    @Column(name = "등급명", length = 50)
    private String gradeName;

    @Column(name = "등급구분", length = 10)
    private String gradeType;

    @Column(name = "지급기준", length = 20)
    private String paymentBasis;

    @Column(name = "적립율", precision = 8, scale = 3)
    private BigDecimal accumulationRate;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

}