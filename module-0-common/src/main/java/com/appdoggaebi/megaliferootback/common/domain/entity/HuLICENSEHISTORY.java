package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "HU_LICENSE_HISTORY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(HuLICENSEHISTORY.Id.class)
public class HuLICENSEHISTORY {

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "CD_LICENCE", length = 10)
    private String cdLicence;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "DT_FLICENCE", length = 8)
    private String dtFlicence;

    @Column(name = "DT_TLICENCE", length = 8)
    private String dtTlicence;

    @Column(name = "LICENSE_NUM", length = 20)
    private String licenseNum;

    @Column(name = "PUBLISH_NAME", length = 50)
    private String publishName;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String noEmp;
        private String cdLicence;
        private Long seqno;
    }
}