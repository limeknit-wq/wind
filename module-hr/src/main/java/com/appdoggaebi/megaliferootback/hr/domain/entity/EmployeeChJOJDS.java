package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_최저업적대상")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeChJOJDS.Id.class)
public class EmployeeChJOJDS {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "업적구분", length = 20)
    private String Category;

    @Column(name = "승인상태", length = 2)
    private String Status;

    @Column(name = "위촉차월")
    private Integer commission2;

    @Column(name = "업적건수", precision = 5, scale = 1)
    private BigDecimal Count;

    @Column(name = "MIP", precision = 13, scale = 1)
    private BigDecimal mip;

    @Column(name = "신계약입력정지", length = 1)
    private String Contract;

    @Column(name = "해촉유예", length = 1)
    private String colUnnamed;

    @Column(name = "해촉유예_파일명", length = 100)
    private String FileName;

    @Column(name = "해촉유예_파일경로", length = 200)
    private String FilePath;

    @Column(name = "유예횟수")
    private Integer colUnnamed2;

    @Column(name = "해촉예정일", length = 8)
    private String colUnnamed3;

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
        private String baseMonth;
        private String employeeCode;
        private String Category;
    }
}