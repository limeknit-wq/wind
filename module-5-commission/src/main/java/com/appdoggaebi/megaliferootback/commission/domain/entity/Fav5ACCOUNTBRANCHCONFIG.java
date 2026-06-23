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
@Table(name = "FAV5_ACCOUNT_BRANCH_CONFIG")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Fav5ACCOUNTBRANCHCONFIG {

    @Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "YN_ACCOUNT", length = 1)
    private String ynAccount;

    @Column(name = "YN_ACCOUNT_V4", length = 1)
    private String ynAccountV4;

    @Column(name = "YN_BATCH", length = 1)
    private String ynBatch;

    @Column(name = "YN_BATCH_V4", length = 1)
    private String ynBatchV4;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}