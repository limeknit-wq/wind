package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "수수료직급변경이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CommissionPositionChangeHistory {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "사원코드")
    private Employee employee;

    @Column(name = "시작일자", length = 10)
    private String startDate;

    @Column(name = "종료일자", length = 10)
    private String endDate;

    @Column(name = "변경구분", length = 10)
    private String changeType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "수수료직급코드")
    private CommissionPositionCode commissionPositionCode;

    @Column(name = "등록자", length = 9)
    private String registrar;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;
}
