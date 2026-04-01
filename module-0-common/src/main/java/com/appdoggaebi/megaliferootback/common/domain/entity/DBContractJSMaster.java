package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "DB계약_접수마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(DBContractJSMaster.Id.class)
public class DBContractJSMaster {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "접수년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "접수회차", length = 3)
    private String Installment;

    @Column(name = "업체코드", length = 10)
    private String Code;

    @Column(name = "DB계약명", length = 80)
    private String dBContractName;

    @Column(name = "신청시작일자", length = 8)
    private String applicationStartDate;

    @Column(name = "신청종료일자", length = 8)
    private String applicationEndDate;

    @Column(name = "비고", length = 500)
    private String remarks;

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
        private Integer serialNumber;
        private String colUnnamed;
        private String Installment;
    }
}