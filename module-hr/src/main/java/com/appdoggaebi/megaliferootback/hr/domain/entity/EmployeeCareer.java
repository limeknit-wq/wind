package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_경력상벌사항")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeCareer.Id.class)
public class EmployeeCareer {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "상벌코드", length = 10)
    private String rewardPenaltyCode;

    @jakarta.persistence.Id
    @Column(name = "사고시작일자", length = 10)
    private String incidentStartDate;

    @jakarta.persistence.Id
    @Column(name = "사고종료일자", length = 10)
    private String incidentEndDate;

    @Column(name = "제재일자", length = 10)
    private String sanctionDate;

    @Column(name = "제재사항", length = 100)
    private String sanctionDetails;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", columnDefinition = "nchar(10)")
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private String rewardPenaltyCode;
        private String incidentStartDate;
        private String incidentEndDate;
    }
}