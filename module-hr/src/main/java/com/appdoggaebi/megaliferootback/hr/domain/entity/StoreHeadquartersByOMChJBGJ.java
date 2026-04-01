package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "점포_본부별업무추진비_계정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreHeadquartersByOMChJBGJ {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "업무추진비_기본")
    private Long colUnnamed;

    @Column(name = "계좌", length = 50)
    private String account;

    @Column(name = "은행", length = 50)
    private String bank;

    @Column(name = "예금주", length = 50)
    private String accountHolder;

    @Column(name = "기본경비계산여부", length = 1)
    private String Yn;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}