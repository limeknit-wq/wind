package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_INSURER_BASEINFO")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsINSURERBASEINFO {

    @Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "INSURER_NAME", length = 50)
    private String insurerName;

    @Column(name = "LICENSE_NUM", length = 15)
    private String licenseNum;

    @Column(name = "CHEIF_NAME", length = 30)
    private String cheifName;

    @Column(name = "KEY_TEL1", length = 15)
    private String keyTel1;

    @Column(name = "KEY_TEL2", length = 15)
    private String keyTel2;

    @Column(name = "HELPDESK_NUM", length = 15)
    private String helpdeskNum;

    @Column(name = "INS_POST", length = 6)
    private String insPost;

    @Column(name = "INS_ADD1", length = 50)
    private String insAdd1;

    @Column(name = "INS_ADD2", length = 60)
    private String insAdd2;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}