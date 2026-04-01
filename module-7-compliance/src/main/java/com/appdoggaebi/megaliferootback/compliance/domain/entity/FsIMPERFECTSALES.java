package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FS_IMPERFECT_SALES")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FsIMPERFECTSALES.Id.class)
public class FsIMPERFECTSALES {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "NM_BRANCH", length = 50)
    private String nmBranch;

    @Column(name = "LIFE_QUALLITY")
    private Long lifeQuallity;

    @Column(name = "LIFE_COMPLAIN")
    private Long lifeComplain;

    @Column(name = "LIFE_NULLITY")
    private Long lifeNullity;

    @Column(name = "LIFE_RETRACT")
    private Long lifeRetract;

    @Column(name = "FIRE_QUALLITY")
    private Long fireQuallity;

    @Column(name = "FIRE_COMPAIN")
    private Long fireCompain;

    @Column(name = "FIRE_NULLITY")
    private Long fireNullity;

    @Column(name = "FIRE_RETRACT")
    private Long fireRetract;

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
        private String accyymm;
        private String cdBranch;
    }
}