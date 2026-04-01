package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_실사이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreSSHistory.Id.class)
public class StoreSSHistory {

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "점검자", length = 100)
    private String colUnnamed;

    @Column(name = "기타점검자", length = 100)
    private String etc;

    @Column(name = "실사시작일", length = 8)
    private String colUnnamed2;

    @Column(name = "실사종료일", length = 8)
    private String colUnnamed3;

    @Column(name = "점검방법", length = 100)
    private String colUnnamed4;

    @Column(name = "점검내용", length = 500)
    private String Content;

    @Column(name = "우편번호", length = 6)
    private String zipCode;

    @Column(name = "주소", length = 200)
    private String colUnnamed5;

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
        private String storeCode;
        private Long serialNumber;
    }
}