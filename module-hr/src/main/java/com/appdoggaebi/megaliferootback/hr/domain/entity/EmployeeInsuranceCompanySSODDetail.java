package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_보험사소속이동상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeInsuranceCompanySSODDetail.Id.class)
public class EmployeeInsuranceCompanySSODDetail {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일련번호")
    private Integer applicationSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "현소속지점코드", length = 10)
    private String SubBranchCode;

    @Column(name = "변경후지점코드", length = 10)
    private String changeSubBranchCode;

    @Column(name = "동일사업단여부", length = 2)
    private String BusinessUnitCodeYn;

    @Column(name = "동일사업단사유", length = 100)
    private String BusinessUnitCode;

    @Column(name = "사업단_처리상태", length = 10)
    private String businessUnitCode_ProcessingStatus;

    @Column(name = "사업단_처리상태일자", length = 8)
    private String businessUnitCode_ProcessingStatusDateValue;

    @Column(name = "사업단_처리내용", length = 100)
    private String businessUnitCode_ProcessingContent;

    @Column(name = "본사_처리상태", length = 10)
    private String ProcessingStatus;

    @Column(name = "본사_처리상태일자", length = 8)
    private String ProcessingStatusDateValue;

    @Column(name = "본사_처리내용", length = 100)
    private String ProcessingContent;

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
        private Integer applicationSerialNumber;
        private String requestDate;
        private String employeeCode;
    }
}