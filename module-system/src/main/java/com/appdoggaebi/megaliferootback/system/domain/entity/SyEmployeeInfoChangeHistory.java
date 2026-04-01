package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_사원정보변경이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyEmployeeInfoChangeHistory.Id.class)
public class SyEmployeeInfoChangeHistory {

    @jakarta.persistence.Id
    @Column(name = "주민번호", length = 13)
    private String residentNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "변경구분코드", length = 10)
    private String changeTypeCode;

    @Column(name = "변경전_사원코드", length = 10)
    private String change_EmployeeCode;

    @Column(name = "변경전_사원명", length = 30)
    private String change_EmployeeName;

    @Column(name = "변경전_정산소속", length = 10)
    private String change_Settlement;

    @Column(name = "변경전_본부", length = 10)
    private String change_HeadquartersCode;

    @Column(name = "변경전_지사", length = 10)
    private String change_BranchCode;

    @Column(name = "변경전_지점", length = 10)
    private String change_SubBranchCode;

    @Column(name = "변경전_팀", length = 10)
    private String change_Team;

    @Column(name = "변경전_본부명", length = 50)
    private String change_HeadquartersName;

    @Column(name = "변경전_지사명", length = 50)
    private String change_BranchName;

    @Column(name = "변경전_지점명", length = 50)
    private String change_SubBranchName;

    @Column(name = "변경전_팀명", length = 50)
    private String change_TeamName;

    @Column(name = "변경전_직책코드", length = 10)
    private String change_PositionCode;

    @Column(name = "변경전_권한그룹", length = 10)
    private String change;

    @Column(name = "변경전_재직상세", length = 50)
    private String change_EmploymentDetail;

    @Column(name = "변경일자_구분코드관련일", length = 10)
    private String changeDateValue_CategoryCodeRelated;

    @Column(name = "변경후_사원코드", length = 10)
    private String change_EmployeeCode2;

    @Column(name = "변경후_사원명", length = 30)
    private String change_EmployeeName2;

    @Column(name = "변경후_정산소속", length = 10)
    private String change_Settlement2;

    @Column(name = "변경후_본부", length = 10)
    private String change_HeadquartersCode2;

    @Column(name = "변경후_지사", length = 10)
    private String change_BranchCode2;

    @Column(name = "변경후_지점", length = 10)
    private String change_SubBranchCode2;

    @Column(name = "변경후_팀", length = 10)
    private String change_Team2;

    @Column(name = "변경후_본부명", length = 50)
    private String change_HeadquartersName2;

    @Column(name = "변경후_지사명", length = 50)
    private String change_BranchName2;

    @Column(name = "변경후_지점명", length = 50)
    private String change_SubBranchName2;

    @Column(name = "변경후_팀명", length = 50)
    private String change_TeamName2;

    @Column(name = "변경후_직책코드", length = 10)
    private String change_PositionCode2;

    @Column(name = "변경후_권한그룹", length = 10)
    private String change2;

    @Column(name = "변경후_재직상세", length = 50)
    private String change_EmploymentDetail2;

    @Column(name = "비고", length = 80)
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
        private String residentNumber;
        private Long serialNumber;
    }
}