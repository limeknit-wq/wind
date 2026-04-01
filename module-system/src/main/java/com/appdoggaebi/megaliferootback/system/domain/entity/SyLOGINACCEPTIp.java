package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_LOGIN_ACCEPT_IP")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyLOGINACCEPTIp {

    @Id
    @Column(name = "NO_SEQ")
    private Long noSeq;

    @Column(name = "IP_FR", length = 30)
    private String ipFr;

    @Column(name = "IP_TO", length = 30)
    private String ipTo;

    @Column(name = "YN_USE", columnDefinition = "char(1)")
    private String ynUse;

    @Column(name = "NM_REMARK", length = 200)
    private String nmRemark;

    @Column(name = "NO_REGIST", length = 7)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 7)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}