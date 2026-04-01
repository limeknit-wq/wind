package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_BGNTREQUESTLIST")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyBGNTREQUESTLIST {

    @Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "PARENT_SEQNO")
    private Long parentSeqno;

    @Column(name = "DT_REQUEST", length = 8)
    private String dtRequest;

    @Column(name = "DT_COMPLETE", length = 8)
    private String dtComplete;

    @Column(name = "EMP_REQUEST", length = 10)
    private String empRequest;

    @Column(name = "TITLE_REQUEST", length = 500)
    private String titleRequest;

    @Column(name = "CON_REQUEST", columnDefinition = "nvarchar(max)")
    private String conRequest;

    @Column(name = "CD_PROGRAM", length = 10)
    private String cdProgram;

    @Column(name = "CD_STATUS", length = 10)
    private String cdStatus;

    @Column(name = "EMP_DEV", length = 10)
    private String empDev;

    @Column(name = "CON_RESPONSE", columnDefinition = "nvarchar(max)")
    private String conResponse;

    @Column(name = "EMP_CONFIRM", length = 10)
    private String empConfirm;

    @Column(name = "DT_CONFIRM", length = 8)
    private String dtConfirm;

    @Column(name = "DT_DEV", length = 8)
    private String dtDev;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}