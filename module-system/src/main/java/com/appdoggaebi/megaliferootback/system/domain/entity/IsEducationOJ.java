package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_교육일정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsEducationOJ {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "과정_일련번호")
    private Long course_SerialNumber;

    @Column(name = "교육일자", length = 8)
    private String educationDateValue;

    @Column(name = "시작시간", length = 4)
    private String colUnnamed;

    @Column(name = "종료시간", length = 4)
    private String colUnnamed2;

    @Column(name = "신청시작일자", length = 8)
    private String applicationStartDate;

    @Column(name = "신청종료일자", length = 8)
    private String applicationEndDate;

    @Column(name = "정원")
    private Integer colUnnamed3;

    @Column(name = "장소", length = 500)
    private String colUnnamed4;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "등록사원", length = 10)
    private String registrationEmployee;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "수정사원", length = 10)
    private String Employee;

}