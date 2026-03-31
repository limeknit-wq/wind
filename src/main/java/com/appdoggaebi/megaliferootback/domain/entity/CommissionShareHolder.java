package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "수수료공유자")
@IdClass(CommissionShareHolder.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CommissionShareHolder {

    @jakarta.persistence.Id
    @Column(name = "계약코드")
    private Integer contractCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "계약코드", insertable = false, updatable = false)
    private ContractMaster contractMaster;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "사원코드", insertable = false, updatable = false)
    private Employee employee;

    @Column(name = "공유구분", columnDefinition = "char(18)")
    private String shareType;

    @Column(name = "공유율", columnDefinition = "char(18)")
    private String shareRate;

    @Column(name = "비고", columnDefinition = "char(18)")
    private String remarks;

    @Column(name = "등록자", columnDefinition = "char(18)")
    private String registrar;

    @Column(name = "시스템일자", columnDefinition = "char(18)")
    private String systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer contractCode;
        private String policyNumber;
        private String employeeCode;
    }
}
