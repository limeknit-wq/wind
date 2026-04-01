package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_출석관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyChSManagement.Id.class)
public class SyChSManagement {

    @jakarta.persistence.Id
    @Column(name = "사원번호", length = 10)
    private String employeeNumber;

    @jakarta.persistence.Id
    @Column(name = "출석일자", length = 8)
    private String DateValue;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "자동출석")
    private Integer colUnnamed;

    @Column(name = "관리자", length = 10)
    private String manager;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeNumber;
        private String DateValue;
    }
}