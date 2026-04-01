package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원점포변경이력_승인처리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeStoreChangeHistorySOProcessing.Id.class)
public class EmployeeStoreChangeHistorySOProcessing {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "조직변경년월", length = 6)
    private String organizationChange;

    @Column(name = "현재팀코드", length = 10)
    private String TeamCode;

    @Column(name = "이동팀코드", length = 10)
    private String TeamCode2;

    @Column(name = "이동지사코드", length = 10)
    private String BranchCode;

    @Column(name = "처리사원코드", length = 10)
    private String processingEmployeeCode;

    @Column(name = "승인사원코드", length = 10)
    private String approvalEmployeeCode;

    @Column(name = "승인일자", length = 8)
    private String approvalDate;

    @Column(name = "승인여부", length = 1)
    private String approvalYn;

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
        private String organizationChange;
    }
}