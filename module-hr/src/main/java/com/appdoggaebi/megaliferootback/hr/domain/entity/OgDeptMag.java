package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "OG_DEPT_MAG")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class OgDeptMag {

    @Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "FIELDNAME", length = 10)
    private String fieldname;

    @Column(name = "REALNAME", length = 100)
    private String realname;

    @Column(name = "ORGLEVEL")
    private Integer orglevel;

    @Column(name = "ORGSORT")
    private Integer orgsort;

    @Column(name = "USE_YN")
    private Integer useYn;

    @Column(name = "DISPLAY_YN")
    private Integer displayYn;

    @Column(name = "REG_NO_EMP")
    private Integer regNoEmp;

    @Column(name = "REGDATE")
    private LocalDateTime regdate;

}