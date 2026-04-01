package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원마스터_암호화")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeMasterOHH {

    @Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "주민번호", columnDefinition = "varbinary(100)")
    private byte[] residentNumber;

    @Column(name = "계좌번호", columnDefinition = "varbinary(100)")
    private byte[] accountNumber;

    @Column(name = "핸드폰", columnDefinition = "varbinary(100)")
    private byte[] colUnnamed;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}