package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "직급코드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PositionCode {

    @Id
    @Column(name = "직급코드", columnDefinition = "char(5)")
    private String positionCode;

    @Column(name = "직급명", length = 50)
    private String positionName;

    @Column(name = "지급율")
    private Double paymentRate;

    @Column(name = "권한명", length = 20)
    private String authorityName;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;
}
