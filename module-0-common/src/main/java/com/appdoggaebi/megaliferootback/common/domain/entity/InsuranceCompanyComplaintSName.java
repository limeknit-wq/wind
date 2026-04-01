package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "보험사민원_생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(InsuranceCompanyComplaintSName.Id.class)
public class InsuranceCompanyComplaintSName {

    @jakarta.persistence.Id
    @Column(name = "지급일자")
    private LocalDateTime paymentDate2;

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
        private LocalDateTime paymentDate2;
        private String agentCode;
        private String 원수사Name;
        private String complaint인성Name;
        private String policyNumber;
        private String imperfectSales사유;
    }
}