package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "보험사코드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class InsuranceCompanyCode {

    @Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @Column(name = "보험사명", length = 30)
    private String insuranceCompanyName;

    @Column(name = "보험사구분", length = 6)
    private String insuranceCompanyType;

    @Column(name = "제휴일자", length = 10)
    private String partnershipDate;

    @Column(name = "등록자", length = 9)
    private String registrar;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;
}
