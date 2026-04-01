package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "OG_DEPTCLASSEMP")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OgDEPTCLASSEMP.Id.class)
public class OgDEPTCLASSEMP {

    @jakarta.persistence.Id
    @Column(name = "DT_REORG", length = 6)
    private String dtReorg;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "CD_JOBPOS", length = 10)
    private String cdJobpos;

    @Column(name = "CD_JOBRES", length = 10)
    private String cdJobres;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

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
        private String dtReorg;
        private String cdDept;
        private String noEmp;
    }
}