package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "보종정리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class InsuranceTypeJR {

    @Id
    @Column(name = "F5")
    private Boolean f5;

    @Column(name = "보험사명", length = 255)
    private String insuranceCompanyName;

    @Column(name = "상품명", length = 255)
    private String productName;

    @Column(name = "보유보종", length = 255)
    private String retentionInsuranceType;

    @Column(name = "상품보종", length = 255)
    private String productInsuranceType;

}