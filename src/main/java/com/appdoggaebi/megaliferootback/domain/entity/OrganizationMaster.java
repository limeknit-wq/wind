package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "조직마스터")
@IdClass(OrganizationMaster.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class OrganizationMaster {

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 7)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 7)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 7)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "팀코드", length = 7)
    private String teamCode;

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
    @JoinColumn(name = "본부코드", insertable = false, updatable = false)
    private Headquarters headquarters;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지사코드", insertable = false, updatable = false)
    private Branch branch;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지점코드", insertable = false, updatable = false)
    private SubBranch subBranch;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "팀코드", insertable = false, updatable = false)
    private Team team;

    @Column(name = "조직명", length = 100)
    private String organizationName;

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
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private String teamCode;
        private String startDate;
        private String endDate;
        private Long serialNumber;
    }
}
