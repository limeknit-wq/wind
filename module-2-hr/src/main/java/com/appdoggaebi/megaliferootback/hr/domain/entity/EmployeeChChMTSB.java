package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_최초멘토사번")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeChChMTSB {

    @Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "멘토사원코드", length = 10)
    private String mentorEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}