package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Entity
@Table(name = "계약_계약상태값관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ContractContractStatusGManagement {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "원수사계약상태", length = 100)
    private String insurerContractStatus;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "계약상세", length = 50)
    private String contractDetail;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "담당자", length = 10)
    private String manager;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}