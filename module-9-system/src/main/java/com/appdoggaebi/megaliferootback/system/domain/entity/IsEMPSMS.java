package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_EMPSMS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsEMPSMS.Id.class)
public class IsEMPSMS {

    @jakarta.persistence.Id
    @Column(name = "NO_GROUP", length = 15)
    private String noGroup;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 15)
    private String noEmp;

    @Column(name = "NM_EMP", length = 30)
    private String nmEmp;

    @Column(name = "HPNO1", length = 16)
    private String hpno1;

    @Column(name = "HPNO2", length = 16)
    private String hpno2;

    @Column(name = "HPNO3", length = 16)
    private String hpno3;

    @Column(name = "HPNO", length = 16)
    private String hpno;

    @Column(name = "NO_REGIST", length = 50)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 50)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String noGroup;
        private String noEmp;
    }
}