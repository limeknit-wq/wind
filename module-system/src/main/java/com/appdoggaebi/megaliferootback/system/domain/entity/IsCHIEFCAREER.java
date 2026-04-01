package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_CHIEF_CAREER")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsCHIEFCAREER.Id.class)
public class IsCHIEFCAREER {

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "CD_CAREER", length = 10)
    private String cdCareer;

    @Column(name = "DT_SWORK", length = 8)
    private String dtSwork;

    @Column(name = "DT_EWORK", length = 8)
    private String dtEwork;

    @Column(name = "CAREER_CON", length = 200)
    private String careerCon;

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
        private String cdCompany;
        private Long seqno;
    }
}