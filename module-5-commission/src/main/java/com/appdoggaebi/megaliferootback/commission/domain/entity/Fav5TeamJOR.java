package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
@Table(name = "FAV5_팀장OR")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Fav5TeamJOR {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "시작년월", length = 6)
    private String colUnnamed;

    @Column(name = "종료년월", length = 6)
    private String colUnnamed2;

    @Column(name = "보험사구분", length = 10)
    private String insuranceCompanyType;

    @Column(name = "팀장코드", length = 20)
    private String teamCode;

    @Column(name = "지점장코드", length = 20)
    private String subBranchCodeCode;

    @Column(name = "지사장코드", length = 20)
    private String branchManagerCode;

    @Column(name = "사업단장코드", length = 20)
    private String businessUnitCodeCode;

    @Column(name = "유치자", length = 20)
    private String colUnnamed3;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록사원코드", length = 20)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 20)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}