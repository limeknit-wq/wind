package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원점포변경이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@IdClass(EmployeeStoreChangeHistory.Id.class)
public class EmployeeStoreChangeHistory {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "시작년월", length = 8)
    private String startMonth;

    @jakarta.persistence.Id
    @Column(name = "종료년월", length = 8)
    private String endMonth;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "채널", length = 10)
    private String channel;

    @Column(name = "직상점포코드", length = 10)
    private String directStoreCode;

    @Column(name = "사업단", length = 10)
    private String businessUnit;

    @Column(name = "본부", length = 10)
    private String headquarters;

    @Column(name = "지사", length = 10)
    private String branch;

    @Column(name = "지점", length = 10)
    private String subBranch;

    @Column(name = "팀", length = 10)
    private String team;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String startMonth;
        private String endMonth;
        private Long serialNumber;
    }
}
