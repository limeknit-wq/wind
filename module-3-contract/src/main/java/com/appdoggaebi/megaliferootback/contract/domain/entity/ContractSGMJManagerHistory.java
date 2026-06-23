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
@Table(name = "계약_수금_모집_관리자이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractSGMJManagerHistory.Id.class)
public class ContractSGMJManagerHistory {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "이관구분", length = 20)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "시작년월", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "종료년월", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "이관후_사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "이관전_사원코드", length = 10)
    private String EmployeeCode2;

    @Column(name = "이관전_조직코드", length = 10)
    private String OrganizationCode;

    @Column(name = "이관전_기관코드", length = 50)
    private String Code;

    @Column(name = "이관상세", length = 50)
    private String Detail;

    @Column(name = "이관일자", length = 10)
    private String DateValue;

    @Column(name = "이관사유", length = 100)
    private String colUnnamed3;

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
        private String insuranceCompanyCode;
        private String policyNumber;
        private String Category;
        private String colUnnamed;
        private String colUnnamed2;
        private Long serialNumber;
    }
}