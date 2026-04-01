package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_수수료계산요소")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeCommissionGSOS.Id.class)
public class EmployeeCommissionGSOS {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "구분코드", length = 10)
    private String categoryCode;

    @Column(name = "Fact1", length = 100)
    private String fact1;

    @Column(name = "Fact2", length = 100)
    private String fact2;

    @Column(name = "Fact3", length = 10)
    private String fact3;

    @Column(name = "Fact4", length = 10)
    private String fact4;

    @Column(name = "Fact5", length = 500)
    private String fact5;

    @Column(name = "순서")
    private Integer sortOrder;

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
        private String employeeCode;
        private String categoryCode;
    }
}