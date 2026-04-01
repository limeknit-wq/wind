package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "생명보험사민원")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SNameInsuranceCompanyComplaint.Id.class)
public class SNameInsuranceCompanyComplaint {

    @jakarta.persistence.Id
    @Column(name = "지급일자", length = 255)
    private String paymentDate2;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 255)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "원수사명", length = 255)
    private String 원수사Name;

    @jakarta.persistence.Id
    @Column(name = "민원인성명", length = 255)
    private String complaint인성Name;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 255)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "불완전판매사유", length = 255)
    private String imperfectSales사유;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String paymentDate2;
        private String agentCode;
        private String 원수사Name;
        private String complaint인성Name;
        private String policyNumber;
        private String imperfectSales사유;
    }
}