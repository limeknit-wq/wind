package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_주주명단")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyJJNameD {

    @Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "주주명", length = 50)
    private String Name;

    @Column(name = "지사", length = 100)
    private String branchCode;

    @Column(name = "지사코드", length = 10)
    private String branchCode2;

    @Column(name = "기타", length = 300)
    private String etc;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

}