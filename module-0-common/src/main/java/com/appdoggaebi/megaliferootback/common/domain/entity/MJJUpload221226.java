package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "모집자_업로드_221226")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MJJUpload221226.Id.class)
public class MJJUpload221226 {

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 255)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 255)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 255)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "보험사사용인코드", length = 255)
    private String insuranceCompanyAgentCode;

    @jakarta.persistence.Id
    @Column(name = "모집자사번", length = 255)
    private String recruiter;

    @jakarta.persistence.Id
    @Column(name = "모집자명", length = 255)
    private String recruiterName;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompany;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String insuranceCompanyAgentCode;
        private String recruiter;
        private String recruiterName;
    }
}