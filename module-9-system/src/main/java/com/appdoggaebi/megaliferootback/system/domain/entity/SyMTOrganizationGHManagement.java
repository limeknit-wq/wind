package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_멀티조직권한관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyMTOrganizationGHManagement.Id.class)
public class SyMTOrganizationGHManagement {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "조직권한구분", length = 10)
    private String organizationCategory;

    @Column(name = "직책구분", length = 10)
    private String Category;

    @Column(name = "사업단", length = 10)
    private String businessUnitCode;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "센터", length = 10)
    private String colUnnamed;

    @Column(name = "팀", length = 10)
    private String teamCode;

    @Column(name = "시작년월", length = 6)
    private String colUnnamed2;

    @Column(name = "종료년월", length = 6)
    private String colUnnamed3;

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
        private String employeeCode;
    }
}