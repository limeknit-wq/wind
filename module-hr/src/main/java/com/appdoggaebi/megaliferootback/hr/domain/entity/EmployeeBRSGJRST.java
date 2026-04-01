package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_블랙_사고자리스트")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeBRSGJRST {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "주민등록번호", length = 13)
    private String RegistrationNumber;

    @Column(name = "사원번호", length = 10)
    private String employeeNumber;

    @Column(name = "성명", length = 50)
    private String Name;

    @Column(name = "사건사고구분", length = 10)
    private String Category;

    @Column(name = "사건사고내용", length = 500)
    private String Content;

    @Column(name = "조치내용", length = 500)
    private String Content2;

    @Column(name = "등록자ID", length = 10)
    private String registrarID;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자ID", length = 10)
    private String modifierID;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}