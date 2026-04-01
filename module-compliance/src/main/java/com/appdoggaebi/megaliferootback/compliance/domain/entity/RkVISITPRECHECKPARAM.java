package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "RK_VISIT_PRECHECK_PARAM")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RkVISITPRECHECKPARAM.Id.class)
public class RkVISITPRECHECKPARAM {

    @jakarta.persistence.Id
    @Column(name = "ENTRY_DATE", length = 10)
    private String entryDate;

    @jakarta.persistence.Id
    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @jakarta.persistence.Id
    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @jakarta.persistence.Id
    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @jakarta.persistence.Id
    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Column(name = "B_EACCYYMM", length = 6)
    private String bEaccyymm;

    @Column(name = "J_EDATE", length = 8)
    private String jEdate;

    @Column(name = "U_SDATE", length = 8)
    private String uSdate;

    @Column(name = "U_EDATE", length = 8)
    private String uEdate;

    @Column(name = "S_SACCYYMM", length = 6)
    private String sSaccyymm;

    @Column(name = "S_EACCYYMM", length = 6)
    private String sEaccyymm;

    @Column(name = "R_EACCYYMM", length = 6)
    private String rEaccyymm;

    @Column(name = "C_EACCYYMM", length = 6)
    private String cEaccyymm;

    @Column(name = "RECEIVE_STS", length = 10)
    private String receiveSts;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String entryDate;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModify;
        private LocalDateTime dtModify;
    }
}