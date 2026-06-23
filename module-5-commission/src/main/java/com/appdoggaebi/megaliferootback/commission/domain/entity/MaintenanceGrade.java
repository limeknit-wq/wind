package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "유지등급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class MaintenanceGrade {

    @Id
    @Column(name = "유지등급")
    private Integer maintenanceGrade;

    @Column(name = "등급명", length = 50)
    private String gradeName;

    @Column(name = "등급구분", length = 10)
    private String gradeType;

    @Column(name = "지급기준", length = 20)
    private String paymentBasis;

    @Column(name = "지급율", precision = 8, scale = 3)
    private BigDecimal paymentRate;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;
}
