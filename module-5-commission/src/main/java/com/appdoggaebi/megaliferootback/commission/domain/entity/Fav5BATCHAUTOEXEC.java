package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV5_BATCH_AUTOEXEC")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5BATCHAUTOEXEC.Id.class)
public class Fav5BATCHAUTOEXEC {

    @jakarta.persistence.Id
    @Column(name = "DT_SCHEDULE", length = 8)
    private String dtSchedule;

    @jakarta.persistence.Id
    @Column(name = "CD_PROC", length = 10)
    private String cdProc;

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "S_PAIDTIMES")
    private Integer sPaidtimes;

    @jakarta.persistence.Id
    @Column(name = "E_PAIDTIMES")
    private Integer ePaidtimes;

    @jakarta.persistence.Id
    @Column(name = "YN_SUCCESS", length = 1)
    private String ynSuccess;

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

    @Column(name = "S_WORK")
    private LocalDateTime sWork;

    @Column(name = "E_WORK")
    private LocalDateTime eWork;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String dtSchedule;
        private String cdProc;
        private String accyymm;
        private Integer sPaidtimes;
        private Integer ePaidtimes;
        private String ynSuccess;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModify;
        private LocalDateTime dtModify;
    }
}