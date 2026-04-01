package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_사용인코드_신규업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeAgentCodeSGUpload {

    @Id
    @Column(name = "EMP_JUMIN", length = 13)
    private String empJumin;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "DELEGATEMPNO", length = 10)
    private String delegatempno;

    @Column(name = "SAWOONNAME", length = 30)
    private String sawoonname;

    @Column(name = "ISR101", length = 20)
    private String isr101;

    @Column(name = "ISR101_DT", length = 8)
    private String isr101Dt;

    @Column(name = "ISR102", length = 20)
    private String isr102;

    @Column(name = "ISR102_DT", length = 8)
    private String isr102Dt;

    @Column(name = "ISR103", length = 20)
    private String isr103;

    @Column(name = "ISR103_DT", length = 8)
    private String isr103Dt;

    @Column(name = "ISR104", length = 20)
    private String isr104;

    @Column(name = "ISR104_DT", length = 8)
    private String isr104Dt;

    @Column(name = "ISR105", length = 20)
    private String isr105;

    @Column(name = "ISR105_DT", length = 8)
    private String isr105Dt;

    @Column(name = "ISR106", length = 20)
    private String isr106;

    @Column(name = "ISR106_DT", length = 8)
    private String isr106Dt;

    @Column(name = "ISR107", length = 20)
    private String isr107;

    @Column(name = "ISR107_DT", length = 8)
    private String isr107Dt;

    @Column(name = "ISR108", length = 20)
    private String isr108;

    @Column(name = "ISR108_DT", length = 8)
    private String isr108Dt;

    @Column(name = "ISR109", length = 20)
    private String isr109;

    @Column(name = "ISR109_DT", length = 8)
    private String isr109Dt;

    @Column(name = "ISR110", length = 20)
    private String isr110;

    @Column(name = "ISR110_DT", length = 8)
    private String isr110Dt;

    @Column(name = "ISR111", length = 20)
    private String isr111;

    @Column(name = "ISR111_DT", length = 8)
    private String isr111Dt;

    @Column(name = "ISR112", length = 20)
    private String isr112;

    @Column(name = "ISR112_DT", length = 8)
    private String isr112Dt;

    @Column(name = "ISR113", length = 20)
    private String isr113;

    @Column(name = "ISR113_DT", length = 8)
    private String isr113Dt;

    @Column(name = "ISR114", length = 20)
    private String isr114;

    @Column(name = "ISR114_DT", length = 8)
    private String isr114Dt;

    @Column(name = "ISR115", length = 20)
    private String isr115;

    @Column(name = "ISR115_DT", length = 8)
    private String isr115Dt;

    @Column(name = "ISR116", length = 20)
    private String isr116;

    @Column(name = "ISR116_DT", length = 8)
    private String isr116Dt;

    @Column(name = "ISR117", length = 20)
    private String isr117;

    @Column(name = "ISR117_DT", length = 8)
    private String isr117Dt;

    @Column(name = "ISR118", length = 20)
    private String isr118;

    @Column(name = "ISR118_DT", length = 8)
    private String isr118Dt;

    @Column(name = "ISR119", length = 20)
    private String isr119;

    @Column(name = "ISR119_DT", length = 8)
    private String isr119Dt;

    @Column(name = "ISR120", length = 20)
    private String isr120;

    @Column(name = "ISR120_DT", length = 8)
    private String isr120Dt;

    @Column(name = "ISR201", length = 20)
    private String isr201;

    @Column(name = "ISR201_DT", length = 8)
    private String isr201Dt;

    @Column(name = "ISR202", length = 20)
    private String isr202;

    @Column(name = "ISR202_DT", length = 8)
    private String isr202Dt;

    @Column(name = "ISR203", length = 20)
    private String isr203;

    @Column(name = "ISR203_DT", length = 8)
    private String isr203Dt;

    @Column(name = "ISR204", length = 20)
    private String isr204;

    @Column(name = "ISR204_DT", length = 8)
    private String isr204Dt;

    @Column(name = "ISR205", length = 20)
    private String isr205;

    @Column(name = "ISR205_DT", length = 8)
    private String isr205Dt;

    @Column(name = "ISR206", length = 20)
    private String isr206;

    @Column(name = "ISR206_DT", length = 8)
    private String isr206Dt;

    @Column(name = "ISR207", length = 20)
    private String isr207;

    @Column(name = "ISR207_DT", length = 8)
    private String isr207Dt;

    @Column(name = "ISR208", length = 20)
    private String isr208;

    @Column(name = "ISR208_DT", length = 8)
    private String isr208Dt;

    @Column(name = "ISR209", length = 20)
    private String isr209;

    @Column(name = "ISR209_DT", length = 8)
    private String isr209Dt;

    @Column(name = "ISR210", length = 20)
    private String isr210;

    @Column(name = "ISR210_DT", length = 8)
    private String isr210Dt;

    @Column(name = "ISR211", length = 20)
    private String isr211;

    @Column(name = "ISR211_DT", length = 8)
    private String isr211Dt;

    @Column(name = "ISR212", length = 20)
    private String isr212;

    @Column(name = "ISR212_DT", length = 8)
    private String isr212Dt;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}