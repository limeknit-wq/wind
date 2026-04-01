package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_FP코드등록신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeFPCodeRegistrationApplication.Id.class)
public class EmployeeFPCodeRegistrationApplication {

    @jakarta.persistence.Id
    @Column(name = "코드부여예정일", length = 8)
    private String code;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "대상FP사원코드", length = 10)
    private String FPEmployeeCode;

    @Column(name = "대상FP지점코드", length = 10)
    private String FPSubBranchCode;

    @Column(name = "대상FP사원명", length = 30)
    private String FPEmployeeName;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "FP코드", length = 20)
    private String fPCode;

    @Column(name = "FP코드부여일", length = 8)
    private String fPCode2;

    @Column(name = "미부여사유", length = 100)
    private String colUnnamed;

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
        private String code;
        private String insuranceCompanyCode;
        private String FPEmployeeCode;
    }
}