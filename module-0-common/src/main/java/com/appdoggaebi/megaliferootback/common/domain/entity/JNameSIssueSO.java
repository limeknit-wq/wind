package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "증명서_발급승인")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(JNameSIssueSO.Id.class)
public class JNameSIssueSO {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "발급일련번호")
    private Long issueSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "증명서구분", length = 10)
    private String NameCategory;

    @Column(name = "결재대상사원번호", length = 10)
    private String EmployeeNumber;

    @Column(name = "결재자직책", length = 3)
    private String colUnnamed;

    @Column(name = "결재자구분", length = 20)
    private String Category;

    @Column(name = "결재상태", length = 10)
    private String Status;

    @Column(name = "결재사원번호", length = 10)
    private String EmployeeNumber2;

    @Column(name = "결재일자", length = 8)
    private String DateValue;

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
        private Long serialNumber;
        private Long issueSerialNumber;
        private String NameCategory;
    }
}