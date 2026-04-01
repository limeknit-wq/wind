package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_MENU_ACCESS_LOG")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyMenuACCESSLog {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "메뉴코드", length = 10)
    private String Code;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

}