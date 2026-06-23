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
@Table(name = "증번관리이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CollectionNumberManagementHistory {

    @Id
    @Column(name = "이력순번")
    private Long history;

    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "변경후사원코드", length = 10)
    private String changeEmployeeCode;

    @Column(name = "변경전사원코드", length = 10)
    private String changeEmployeeCode2;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 100)
    private String policyNumber;

    @Column(name = "변경후본부코드", length = 10)
    private String changeHeadquartersCode;

    @Column(name = "변경후지사코드", length = 10)
    private String changeBranchCode;

    @Column(name = "변경후지점코드", length = 10)
    private String changeSubBranchCode;

    @Column(name = "변경전본부코드", length = 10)
    private String changeHeadquartersCode2;

    @Column(name = "변경전지사코드", length = 10)
    private String changeBranchCode2;

    @Column(name = "변경전지점코드", length = 10)
    private String changeSubBranchCode2;

    @Column(name = "변경후사용인코드", length = 50)
    private String changeAgentCode;

    @Column(name = "변경전사용인코드", length = 50)
    private String changeAgentCode2;

    @Column(name = "증번관리SEQ")
    private Long policyNumberManagementSeq;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

}