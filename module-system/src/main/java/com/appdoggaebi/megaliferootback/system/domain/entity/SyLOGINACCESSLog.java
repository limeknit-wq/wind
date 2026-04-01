package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_LOGIN_ACCESS_LOG")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyLOGINACCESSLog {

    @Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "LOGIN_DT", length = 8)
    private String loginDt;

    @Column(name = "LOGIN_TM", length = 6)
    private String loginTm;

    @Column(name = "ID_USER", length = 10)
    private String idUser;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "LOGINYN", length = 1)
    private String loginyn;

    @Column(name = "MOBILEYN", length = 1)
    private String mobileyn;

    @Column(name = "MOBILEDEVICE", length = 100)
    private String mobiledevice;

    @Column(name = "ERRORMSG", length = 50)
    private String errormsg;

    @Column(name = "ACCESS_IP", length = 30)
    private String accessIp;

    @Column(name = "ACCESS_MAC", length = 50)
    private String accessMac;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

}