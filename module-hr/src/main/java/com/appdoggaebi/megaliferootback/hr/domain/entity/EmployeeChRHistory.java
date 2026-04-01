package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_출력이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeChRHistory {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "구분", length = 10)
    private String category;

    @Column(name = "출력시간")
    private LocalDateTime colUnnamed;

}