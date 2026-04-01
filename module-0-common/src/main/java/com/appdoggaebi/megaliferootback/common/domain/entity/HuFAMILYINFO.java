package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "HU_FAMILYINFO")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(HuFAMILYINFO.Id.class)
public class HuFAMILYINFO {

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "CD_FAMREL", length = 10)
    private String cdFamrel;

    @jakarta.persistence.Id
    @Column(name = "NM_FAMNAME", length = 30)
    private String nmFamname;

    @Column(name = "NM_FAMJOB", length = 100)
    private String nmFamjob;

    @Column(name = "NM_FAMCOMPANY", length = 100)
    private String nmFamcompany;

    @Column(name = "NM_FAMJOBDUTY", length = 10)
    private String nmFamjobduty;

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
        private String cdFamrel;
        private String nmFamname;
    }
}