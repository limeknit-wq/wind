package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "증권번호별월초")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PolicyNumber2ByOCh.Id.class)
public class PolicyNumber2ByOCh {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "제휴사명", length = 50)
    private String partnerCompanyName;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "환산보험료")
    private Long convertedPremium;

    @jakarta.persistence.Id
    @Column(name = "월초구분", length = 5)
    private String monthStartType;

    @jakarta.persistence.Id
    @Column(name = "환산구분", length = 5)
    private String conversionCategory;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 50)
    private String remarks;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDateValue;
        private String partnerCompanyName;
        private String policyNumber;
        private Long premium;
        private Long convertedPremium;
        private String monthStartType;
        private String conversionCategory;
        private String remarks;
    }
}