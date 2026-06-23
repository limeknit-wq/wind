package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
import java.math.BigDecimal;

@Entity
@Table(name = "수수료공유자_엑셀작업")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionShareHolderOSJO.Id.class)
public class CommissionShareHolderOSJO {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 50)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "마감월", length = 10)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "사원코드1", length = 9)
    private String employeeCode1;

    @Column(name = "모집인1", length = 50)
    private String col1;

    @Column(name = "공유율1", precision = 5, scale = 2)
    private BigDecimal shareRate1;

    @Column(name = "사원코드2", length = 9)
    private String employeeCode2;

    @Column(name = "모집인2", length = 50)
    private String col2;

    @Column(name = "공유율2", precision = 5, scale = 2)
    private BigDecimal shareRate2;

    @Column(name = "사원코드3", length = 9)
    private String employeeCode3;

    @Column(name = "모집인3", length = 50)
    private String col3;

    @Column(name = "공유율3", precision = 5, scale = 2)
    private BigDecimal shareRate3;

    @Column(name = "사원코드4", length = 9)
    private String employeeCode4;

    @Column(name = "모집인4", length = 50)
    private String col4;

    @Column(name = "공유율4", precision = 5, scale = 2)
    private BigDecimal shareRate4;

    @Column(name = "작업여부", length = 1)
    private String Yn;

    @Column(name = "보험사명", length = 50)
    private String insuranceCompanyName;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyCode;
        private String closing;
        private String policyNumber;
    }
}