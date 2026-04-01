package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_팀장등급_변경이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeTeamJDGChangeHistory.Id.class)
public class EmployeeTeamJDGChangeHistory {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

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
    @Column(name = "팀장등급", length = 3)
    private String teamLeaderGrade;

    @Column(name = "비고", length = 100)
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
        private Long serialNumber;
        private String employeeCode;
        private String startDate;
        private String endDate;
        private String teamLeaderGrade;
    }
}