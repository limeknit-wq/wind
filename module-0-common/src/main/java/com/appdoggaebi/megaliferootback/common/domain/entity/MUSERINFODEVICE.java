package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "M_USERINFO_DEVICE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MUSERINFODEVICE.Id.class)
public class MUSERINFODEVICE {

    @jakarta.persistence.Id
    @Column(name = "userid", length = 15)
    private String userid;

    @jakarta.persistence.Id
    @Column(name = "device_model", length = 100)
    private String deviceModel;

    @jakarta.persistence.Id
    @Column(name = "device_platform", length = 20)
    private String devicePlatform;

    @jakarta.persistence.Id
    @Column(name = "device_uuid", length = 64)
    private String deviceUuid;

    @jakarta.persistence.Id
    @Column(name = "device_version", length = 30)
    private String deviceVersion;

    @jakarta.persistence.Id
    @Column(name = "push_userid", length = 50)
    private String pushUserid;

    @jakarta.persistence.Id
    @Column(name = "login_info")
    private Integer loginInfo;

    @jakarta.persistence.Id
    @Column(name = "auto_login", length = 1)
    private String autoLogin;

    @jakarta.persistence.Id
    @Column(name = "AUDIT_DTM")
    private LocalDateTime auditDtm;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String userid;
        private String deviceModel;
        private String devicePlatform;
        private String deviceUuid;
        private String deviceVersion;
        private String pushUserid;
        private Integer loginInfo;
        private String autoLogin;
        private LocalDateTime auditDtm;
    }
}