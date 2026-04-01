package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_INCOMECAR_TYPE1")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsINCOMECARTYPE1.Id.class)
public class IsINCOMECARTYPE1 {

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "원수사코드", length = 10)
    private String Code;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "계약일", length = 8)
    private String contract;

    @Column(name = "수납구분", length = 10)
    private String collectionCategory;

    @Column(name = "물건구분", length = 10)
    private String Category;

    @Column(name = "보험종목", length = 200)
    private String insurance;

    @Column(name = "피보험자", length = 30)
    private String insured;

    @Column(name = "피보험자주민번호", length = 15)
    private String insuredResidentNumber;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "인수지역", length = 100)
    private String colUnnamed;

    @Column(name = "지급율", precision = 18, scale = 4)
    private BigDecimal paymentRate;

    @Column(name = "수수료", precision = 18, scale = 4)
    private BigDecimal commission;

    @Column(name = "담당자", length = 30)
    private String manager;

    @Column(name = "지사명", length = 30)
    private String branchName;

    @Column(name = "업무구분", length = 50)
    private String Category2;

    @Column(name = "등록사번코드", length = 10)
    private String registrationCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사번코드", length = 10)
    private String Code2;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String branchCode;
        private String baseMonth;
        private Long serialNumber;
    }
}