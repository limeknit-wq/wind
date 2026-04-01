package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_대량작업이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyDRJOHistory {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "프로시져명", length = 200)
    private String Name;

    @Column(name = "작업사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "작업명칭", length = 200)
    private String Name2;

    @Column(name = "작업완료여부", length = 1)
    private String Yn;

    @Column(name = "시작일시")
    private LocalDateTime colUnnamed;

    @Column(name = "종료일시")
    private LocalDateTime colUnnamed2;

    @Column(name = "업무부문", length = 100)
    private String colUnnamed3;

}