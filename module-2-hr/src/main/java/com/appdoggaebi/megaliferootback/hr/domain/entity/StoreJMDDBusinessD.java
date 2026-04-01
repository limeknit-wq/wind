package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_직무담당사업단")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreJMDDBusinessD.Id.class)
public class StoreJMDDBusinessD {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "담당사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "회계", length = 1)
    private String colUnnamed;

    @Column(name = "인사", length = 1)
    private String colUnnamed2;

    @Column(name = "수수료", length = 1)
    private String commission;

    @Column(name = "계약", length = 1)
    private String contract;

    @Column(name = "민원", length = 1)
    private String complaint;

    @Column(name = "준법", length = 1)
    private String colUnnamed3;

    @Column(name = "보증", length = 1)
    private String guarantee;

    @Column(name = "휴대폰", length = 15)
    private String mobile;

    @Column(name = "전화번호", length = 50)
    private String phoneNumber;

    @Column(name = "팩스", length = 50)
    private String colUnnamed4;

    @Column(name = "이메일", length = 80)
    private String email;

    @Column(name = "비고", length = 500)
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
        private Integer serialNumber;
        private String EmployeeCode;
    }
}