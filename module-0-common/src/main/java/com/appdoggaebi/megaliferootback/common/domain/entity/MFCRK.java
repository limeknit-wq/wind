package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "M_FC랭킹")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class MFCRK {

    @Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "w1")
    private Integer w1;

    @Column(name = "w2")
    private Integer w2;

    @Column(name = "w3")
    private Integer w3;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

}