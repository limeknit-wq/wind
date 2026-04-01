package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "리스크_보험사민원_민원사유코드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskInsuranceCompanyComplaintComplaintSOCode.Id.class)
public class RiskInsuranceCompanyComplaintComplaintSOCode {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "민원유형_소분류코드", length = 10)
    private String complaintType_ClassificationCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String complaintType_ClassificationCode;
    }
}