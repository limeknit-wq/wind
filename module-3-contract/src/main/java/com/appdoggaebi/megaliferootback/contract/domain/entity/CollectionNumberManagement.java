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

@Entity
@Table(name = "증번관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CollectionNumberManagement.Id.class)
public class CollectionNumberManagement {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "보험사명", length = 50)
    private String insuranceCompanyName;

    @Column(name = "보험사코드", length = 50)
    private String insuranceCompanyCode;

    @Column(name = "사업단명", length = 50)
    private String businessUnitName;

    @Column(name = "사업단코드", length = 50)
    private String businessUnitCode2;

    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @Column(name = "사원명", length = 50)
    private String employeeName;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private Long seq;
    }
}