package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_평가관리_멘티평가")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeePGManagementMTPG.Id.class)
public class EmployeePGManagementMTPG {

    @jakarta.persistence.Id
    @Column(name = "평가기준년월", length = 6)
    private String evaluationCriteria;

    @jakarta.persistence.Id
    @Column(name = "대상사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "소속지점코드", length = 10)
    private String SubBranchCode;

    @Column(name = "멘토사원코드", length = 10)
    private String EmployeeCode2;

    @Column(name = "직전누계MC")
    private Long MC;

    @Column(name = "직전누계신인C")
    private Long C;

    @Column(name = "평가년월유지율", length = 10)
    private String MaintenanceRate;

    @Column(name = "jw횟수")
    private Integer jw;

    @Column(name = "jw달성여부", length = 1)
    private String jwYn;

    @Column(name = "독립FP가능여부", length = 1)
    private String FPYn;

    @Column(name = "MP추천여부", length = 1)
    private String mPYn;

    @Column(name = "본사처리_시작년월", length = 6)
    private String Processing;

    @Column(name = "본사처리_처리일자", length = 8)
    private String Processing_ProcessDate;

    @Column(name = "본사처리_본사승인", length = 1)
    private String Processing2;

    @Column(name = "본사처리_처리사원", length = 10)
    private String Processing_ProcessingEmployee;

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
        private String evaluationCriteria;
        private String EmployeeCode;
    }
}