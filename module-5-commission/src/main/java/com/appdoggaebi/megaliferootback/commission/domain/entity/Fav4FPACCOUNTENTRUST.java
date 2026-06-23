package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV4_FPACCOUNT_ENTRUST")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Fav4FPACCOUNTENTRUST {

    @Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "YN_ENTRUST", length = 1)
    private String ynEntrust;

    @Column(name = "DT_ENTRUST", length = 6)
    private String dtEntrust;

    @Column(name = "YN_ROWDATA", length = 1)
    private String ynRowdata;

    @Column(name = "S_PAIDTIMES")
    private Integer sPaidtimes;

    @Column(name = "E_PAIDTIMES")
    private Integer ePaidtimes;

    @Column(name = "YN_ACCOUNT", length = 1)
    private String ynAccount;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}