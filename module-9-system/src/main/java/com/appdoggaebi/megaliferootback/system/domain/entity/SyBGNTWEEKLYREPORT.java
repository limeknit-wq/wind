package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_BGNTWEEKLYREPORT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyBGNTWEEKLYREPORT {

    @Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "DT_S_THISWEEK", length = 8)
    private String dtSThisweek;

    @Column(name = "DT_E_THISWEEK", length = 8)
    private String dtEThisweek;

    @Column(name = "CON_THISWEEK", columnDefinition = "nvarchar(max)")
    private String conThisweek;

    @Column(name = "DT_S_NEXTWEEK", length = 8)
    private String dtSNextweek;

    @Column(name = "DT_E_NEXTWEEK", length = 8)
    private String dtENextweek;

    @Column(name = "CON_NEXTWEEK", columnDefinition = "nvarchar(max)")
    private String conNextweek;

    @Column(name = "GBN_OLD")
    private Integer gbnOld;

    @Column(name = "CON_ISSUE", columnDefinition = "nvarchar(max)")
    private String conIssue;

    @Column(name = "CON_HELP", columnDefinition = "nvarchar(max)")
    private String conHelp;

    @Column(name = "DEPT_HELP", length = 100)
    private String deptHelp;

    @Column(name = "DT_HELP", length = 8)
    private String dtHelp;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}