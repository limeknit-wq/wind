package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_보수교육관리_업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeBSEducationManagementUpload.Id.class)
public class EmployeeBSEducationManagementUpload {

    @jakarta.persistence.Id
    @Column(name = "협회고유번호", length = 50)
    private String associationUniqueNumber;

    @jakarta.persistence.Id
    @Column(name = "반영일자", length = 8)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "이수시작일", length = 8)
    private String completion;

    @jakarta.persistence.Id
    @Column(name = "이수종료일", length = 8)
    private String completion2;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "매칭여부", length = 2)
    private String Yn;

    @Column(name = "이수기간", length = 30)
    private String completion3;

    @Column(name = "생보_보수교육수료일", length = 8)
    private String Education;

    @Column(name = "손보_보수교육수료일", length = 8)
    private String Education2;

    @Column(name = "제3보_보수교육수료일", length = 8)
    private String col3_Education;

    @Column(name = "공통외부_보수교육수료일", length = 100)
    private String External_Education;

    @Column(name = "공통내부_보수교육수료일", length = 8)
    private String Education3;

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
        private String associationUniqueNumber;
        private String DateValue;
        private String completion;
        private String completion2;
    }
}