package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_EDUCATION_MAIN")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsEDUCATIONMain {

    @Id
    @Column(name = "EDU_SEQ")
    private Long eduSeq;

    @Column(name = "EDU_ISRCD", length = 10)
    private String eduIsrcd;

    @Column(name = "EDU_SDT", length = 8)
    private String eduSdt;

    @Column(name = "EDU_EDT", length = 8)
    private String eduEdt;

    @Column(name = "EDU_DT", length = 8)
    private String eduDt;

    @Column(name = "EDU_STM", length = 4)
    private String eduStm;

    @Column(name = "EDU_ETM", length = 4)
    private String eduEtm;

    @Column(name = "EDU_CURRICULUM", length = 250)
    private String eduCurriculum;

    @Column(name = "EDU_COURSEDETAIL", length = 500)
    private String eduCoursedetail;

    @Column(name = "EDU_PLACE", length = 100)
    private String eduPlace;

    @Column(name = "TIMELIMIT_SDT", length = 8)
    private String timelimitSdt;

    @Column(name = "TIMELIMIT_EDT", length = 8)
    private String timelimitEdt;

    @Column(name = "MAX_PERSON")
    private Integer maxPerson;

    @Column(name = "EDU_BIGO", length = 300)
    private String eduBigo;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}