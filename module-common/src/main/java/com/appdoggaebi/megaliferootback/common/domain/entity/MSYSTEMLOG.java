package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "M_SYSTEMLOG")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class MSYSTEMLOG {

    @Id
    @Column(name = "IDX")
    private Integer idx;

    @Column(name = "USERID", length = 15)
    private String userid;

    @Column(name = "USER_AGENT", length = 300)
    private String userAgent;

    @Column(name = "USER_DEVICE", length = 10)
    private String userDevice;

    @Column(name = "IPADDR", length = 20)
    private String ipaddr;

    @Column(name = "CONNTIME")
    private LocalDateTime conntime;

    @Column(name = "SERVICE_TYPE", length = 10)
    private String serviceType;

    @Column(name = "AUTH_USEFLAG", length = 1)
    private String authUseflag;

    @Column(name = "AUDIT_DTM")
    private LocalDateTime auditDtm;

}