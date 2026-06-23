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
@Table(name = "FAV5_ACCOUNT_CLOSE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5ACCOUNTCLOSE.Id.class)
public class Fav5ACCOUNTCLOSE {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "YN_DISPLAY", length = 1)
    private String ynDisplay;

    @jakarta.persistence.Id
    @Column(name = "YN_ROWDATA", length = 1)
    private String ynRowdata;

    @jakarta.persistence.Id
    @Column(name = "YN_CLOSEBTN", length = 1)
    private String ynClosebtn;

    @jakarta.persistence.Id
    @Column(name = "YN_CLOSE", length = 1)
    private String ynClose;

    @jakarta.persistence.Id
    @Column(name = "YN_CLOSE_SECOND", length = 1)
    private String ynCloseSecond;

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

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String accyymm;
        private String cdBranch;
        private String ynDisplay;
        private String ynRowdata;
        private String ynClosebtn;
        private String ynClose;
        private String ynCloseSecond;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModify;
        private LocalDateTime dtModify;
    }
}