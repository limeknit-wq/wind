package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "직급변경이력")
@IdClass(PositionChangeHistory.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PositionChangeHistory {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "사원코드", insertable = false, updatable = false)
    private Employee employee;

    @Column(name = "시작일자", length = 10)
    private String startDate;

    @Column(name = "종료일자", length = 10)
    private String endDate;

    @Column(name = "재직구분", length = 10)
    private String employmentType;

    @Column(name = "변경구분", length = 10)
    private String changeType;

    @Column(name = "직급코드", length = 5)
    private String positionCode;

    @Column(name = "등록자", length = 9)
    private String registrar;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String employeeCode;
    }
}
