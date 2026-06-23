package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "계약마스터_개인정보동의이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMasterPrivacyConsentHistory.Id.class)
public class ContractMasterPrivacyConsentHistory {

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "개인구분", length = 1)
    private String Category;

    @Column(name = "친권자관계", length = 20)
    private String colUnnamed;

    @Column(name = "친권자명", length = 20)
    private String Name;

    @Column(name = "개인정보제공동의여부", length = 1)
    private String privacyInfoConsentYn;

    @Column(name = "개인정보수집이용동의여부", length = 1)
    private String privacyInfoConsentYn2;

    @Column(name = "가입권유전화", length = 1)
    private String Telephone;

    @Column(name = "가입권유SMS", length = 1)
    private String SMS;

    @Column(name = "가입권유메일", length = 1)
    private String colUnnamed2;

    @Column(name = "가입권유우편", length = 1)
    private String Mail;

    @Column(name = "정보제공신청일자", length = 8)
    private String infoRequestDate;

    @Column(name = "정보제공신청기간", length = 1)
    private String infoApplication;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long seq;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}