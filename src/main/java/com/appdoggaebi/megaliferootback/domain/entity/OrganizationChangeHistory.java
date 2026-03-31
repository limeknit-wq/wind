package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "조직변경이력")
@IdClass(OrganizationChangeHistory.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class OrganizationChangeHistory {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 10)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 10)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "사원코드", insertable = false, updatable = false)
    private Employee employee;

    @Column(name = "변경일자", length = 10)
    private String changeDate;

    @Column(name = "변경구분", length = 20)
    private String changeType;

    @Column(name = "본부코드", length = 7)
    private String headquartersCode;

    @Column(name = "지사코드", length = 7)
    private String branchCode;

    @Column(name = "지점코드", length = 7)
    private String subBranchCode;

    @Column(name = "팀코드", length = 7)
    private String teamCode;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String startDate;
        private String endDate;
        private Long serialNumber;
    }
}
