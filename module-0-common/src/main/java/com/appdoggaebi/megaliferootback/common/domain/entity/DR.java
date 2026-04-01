package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "달력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class DR {

    @Id
    @Column(name = "일자", length = 10)
    private String dateValue;

    @Column(name = "요일명", length = 10)
    private String Name;

    @Column(name = "요일수")
    private Integer colUnnamed;

    @Column(name = "일")
    private Integer colUnnamed2;

    @Column(name = "년일")
    private Integer colUnnamed3;

    @Column(name = "주간")
    private Integer colUnnamed4;

    @Column(name = "년주간")
    private Integer colUnnamed5;

    @Column(name = "영문", length = 10)
    private String colUnnamed6;

    @Column(name = "월")
    private Integer month;

    @Column(name = "년")
    private Integer colUnnamed7;

    @Column(name = "분기")
    private Integer colUnnamed8;

    @Column(name = "반기")
    private Integer colUnnamed9;

    @Column(name = "공휴일여부", length = 1)
    private String Yn;

    @Column(name = "공휴일명칭", length = 100)
    private String Name2;

}