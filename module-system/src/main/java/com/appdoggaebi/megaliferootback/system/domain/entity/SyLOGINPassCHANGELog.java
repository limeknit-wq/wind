package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_LOGIN_PASS_CHANGE_LOG")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyLOGINPassCHANGELog {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "사원명", length = 40)
    private String employeeName;

    @Column(name = "사업단", length = 10)
    private String businessUnitCode;

    @Column(name = "사업단명", length = 80)
    private String businessUnitName;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "본부명", length = 80)
    private String headquartersName;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "지점명", length = 80)
    private String subBranchName;

    @Column(name = "센터", length = 10)
    private String colUnnamed;

    @Column(name = "센터명", length = 80)
    private String Name;

    @Column(name = "팀", length = 10)
    private String teamCode;

    @Column(name = "팀명", length = 80)
    private String teamName;

    @Column(name = "직책코드_new", length = 10)
    private String positionCode_new;

    @Column(name = "직책명_new", length = 50)
    private String Name_new;

    @Column(name = "권한코드", length = 10)
    private String authorityCode;

    @Column(name = "권한명", length = 50)
    private String Name2;

    @Column(name = "조직권한코드", length = 10)
    private String organizationAuthorityCode;

    @Column(name = "조직권한명", length = 40)
    private String organizationName;

    @Column(name = "조직권한레벨")
    private Integer organization;

    @Column(name = "변경일시")
    private LocalDateTime change;

    @Column(name = "IP", length = 30)
    private String ip;

    @Column(name = "직책코드", length = 10)
    private String positionCode;

    @Column(name = "직책명", length = 100)
    private String Name3;

    @Column(name = "직급코드_new", length = 10)
    private String positionGradeCode_new;

    @Column(name = "직급명_new", length = 100)
    private String positionGradeName_new;

    @Column(name = "변경구분", length = 50)
    private String changeType;

    @Column(name = "접속시도횟수")
    private Integer colUnnamed2;

}