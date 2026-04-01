package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_교육과정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsEducationCourse {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "교육주체", length = 10)
    private String education;

    @Column(name = "교육과정", length = 250)
    private String educationCourse;

    @Column(name = "교육내용", length = 500)
    private String educationContent;

    @Column(name = "신청대상", length = 300)
    private String application;

    @Column(name = "등록사원", length = 10)
    private String registrationEmployee;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원", length = 10)
    private String Employee;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}