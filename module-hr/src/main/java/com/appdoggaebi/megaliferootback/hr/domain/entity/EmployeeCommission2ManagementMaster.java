package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_위촉관리_마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeCommission2ManagementMaster.Id.class)
public class EmployeeCommission2ManagementMaster {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "위촉년월", length = 6)
    private String commission2;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "위촉차수")
    private Integer commission22;

    @Column(name = "위촉접수명", length = 100)
    private String commission2Name;

    @Column(name = "신청시작일자", length = 8)
    private String applicationStartDate;

    @Column(name = "신청종료일자", length = 8)
    private String applicationEndDate;

    @Column(name = "위촉일자", length = 8)
    private String commissionDate;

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
        private String commission2;
        private String insuranceCompanyCode;
        private Integer commission22;
    }
}