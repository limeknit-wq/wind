package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_해촉자관리_상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeHChJManagementDetail.Id.class)
public class EmployeeHChJManagementDetail {

    @jakarta.persistence.Id
    @Column(name = "해촉일련번호")
    private Integer SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "해촉사원코드", length = 10)
    private String EmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "수금이관대상자_사원코드", length = 10)
    private String collectionTransfer_EmployeeCode;

    @Column(name = "수금이관대상자_사용인코드", length = 50)
    private String collectionTransfer_AgentCode;

    @Column(name = "수금이관_계약건수")
    private Integer collectionTransfer_ContractCount;

    @Column(name = "전권이관여부", length = 1)
    private String Yn;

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
        private Integer SerialNumber;
        private String EmployeeCode;
        private String insuranceCompanyCode;
    }
}