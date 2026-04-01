package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_휴가신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeHGApplication.Id.class)
public class EmployeeHGApplication {

    @jakarta.persistence.Id
    @Column(name = "휴가일련번호")
    private Integer SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "휴가구분", length = 1)
    private String Category;

    @Column(name = "휴가시작일자", length = 8)
    private String StartDate;

    @Column(name = "휴가종료일자", length = 8)
    private String EndDate;

    @Column(name = "휴가기간", precision = 2, scale = 1)
    private BigDecimal colUnnamed;

    @Column(name = "승인상태", length = 3)
    private String Status;

    @Column(name = "승인일자", length = 10)
    private String approvalDate;

    @Column(name = "승인자", length = 10)
    private String approver;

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
        private Integer SerialNumber;
        private String requestDate;
        private String employeeCode;
        private String Category;
    }
}