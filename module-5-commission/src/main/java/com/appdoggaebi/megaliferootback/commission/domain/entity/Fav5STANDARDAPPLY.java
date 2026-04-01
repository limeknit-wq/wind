package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV5_STANDARD_APPLY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5STANDARDAPPLY.Id.class)
public class Fav5STANDARDAPPLY {

    @jakarta.persistence.Id
    @Column(name = "KAPPLY_YYMM", length = 6)
    private String kapplyYymm;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "YN_USE", length = 1)
    private String ynUse;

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
        private String kapplyYymm;
        private String cdDept;
    }
}