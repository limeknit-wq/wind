package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_법인서류신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeBODocumentApplication.Id.class)
public class EmployeeBODocumentApplication {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청자사원코드", length = 10)
    private String applicationEmployeeCode;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "등기부등본서류")
    private Integer Document;

    @Column(name = "법인인감1부서류")
    private Integer col1Document;

    @Column(name = "법인인감2부서류")
    private Integer col2Document;

    @Column(name = "발급용도", length = 200)
    private String issue;

    @Column(name = "제출처", length = 200)
    private String colUnnamed;

    @Column(name = "서류금액")
    private Long documentAmount;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "사업단_처리상태", length = 3)
    private String businessUnitCode_ProcessingStatus;

    @Column(name = "사업단_승인사원코드", length = 10)
    private String businessUnitCode_EmployeeCode;

    @Column(name = "사업단_처리상세", length = 300)
    private String businessUnitCode_ProcessingDetail;

    @Column(name = "본사_처리상태", length = 3)
    private String ProcessingStatus;

    @Column(name = "본사_승인사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "본사_등본")
    private Integer colUnnamed2;

    @Column(name = "본사_대표1")
    private Integer col1;

    @Column(name = "본사_대표2")
    private Integer col2;

    @Column(name = "본사_처리상세", length = 300)
    private String ProcessingDetail;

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
        private String applicationEmployeeCode;
    }
}