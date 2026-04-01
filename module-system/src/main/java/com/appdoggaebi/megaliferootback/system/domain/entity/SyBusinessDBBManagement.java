package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_사업단비번관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyBusinessDBBManagement.Id.class)
public class SyBusinessDBBManagement {

    @jakarta.persistence.Id
    @Column(name = "소속사업단", length = 10)
    private String affiliatedBusinessUnit;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "비밀번호", length = 15)
    private String Number;

    @Column(name = "이전비밀번호", length = 15)
    private String Number2;

    @Column(name = "비번변경일자")
    private LocalDateTime ChangeDateValue;

    @Column(name = "사용여부", length = 1)
    private String useYn;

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
        private String affiliatedBusinessUnit;
        private String employeeCode;
    }
}