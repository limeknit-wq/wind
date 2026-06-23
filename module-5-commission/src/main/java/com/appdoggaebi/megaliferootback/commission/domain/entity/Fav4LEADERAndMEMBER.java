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
@Table(name = "FAV4_LEADER_AND_MEMBER")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav4LEADERAndMEMBER.Id.class)
public class Fav4LEADERAndMEMBER {

    @jakarta.persistence.Id
    @Column(name = "LEADER_NO_EMP", length = 10)
    private String leaderNoEmp;

    @jakarta.persistence.Id
    @Column(name = "MEMBER_NO_EMP", length = 10)
    private String memberNoEmp;

    @Column(name = "LEADER_CD_BRANCH", length = 10)
    private String leaderCdBranch;

    @Column(name = "MEMBER_CD_BRANCH", length = 10)
    private String memberCdBranch;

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
        private String leaderNoEmp;
        private String memberNoEmp;
    }
}