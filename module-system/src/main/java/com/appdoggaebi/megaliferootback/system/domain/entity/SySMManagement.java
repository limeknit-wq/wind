package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_설문관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SySMManagement.Id.class)
public class SySMManagement {

    @jakarta.persistence.Id
    @Column(name = "대분류")
    private Integer Classification;

    @jakarta.persistence.Id
    @Column(name = "중분류")
    private Integer Classification2;

    @jakarta.persistence.Id
    @Column(name = "소분류")
    private Integer Classification3;

    @Column(name = "모드", length = 50)
    private String colUnnamed;

    @Column(name = "제목", length = 500)
    private String title;

    @Column(name = "부제", length = 500)
    private String colUnnamed2;

    @Column(name = "문항", length = 500)
    private String colUnnamed3;

    @Column(name = "답변", length = 500)
    private String colUnnamed4;

    @Column(name = "보기타입", length = 50)
    private String Etc;

    @Column(name = "보기갯수")
    private Integer colUnnamed5;

    @Column(name = "직접입력여부")
    private Integer Yn;

    @Column(name = "점수")
    private Integer colUnnamed6;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "순서")
    private Integer sortOrder;

    @Column(name = "사용여부")
    private Integer useYn;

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
        private Integer Classification;
        private Integer Classification2;
        private Integer Classification3;
    }
}