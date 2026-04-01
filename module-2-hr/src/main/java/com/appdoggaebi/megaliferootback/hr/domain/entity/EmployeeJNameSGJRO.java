package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_증명서결재라인")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeJNameSGJRO.Id.class)
public class EmployeeJNameSGJRO {

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "결재구분", length = 10)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 10)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 10)
    private String endDate;

    @Column(name = "결재라인", length = 10)
    private String colUnnamed;

    @Column(name = "결재사원코드", length = 10)
    private String EmployeeCode;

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
        private String storeCode;
        private Long serialNumber;
        private String Category;
        private String startDate;
        private String endDate;
    }
}