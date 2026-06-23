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
@Table(name = "FAV5_ACCOUNT_ITEM_ORDER")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5ACCOUNTItemORDER.Id.class)
public class Fav5ACCOUNTItemORDER {

    @jakarta.persistence.Id
    @Column(name = "RUNORDER")
    private Integer runorder;

    @jakarta.persistence.Id
    @Column(name = "VER")
    private Integer ver;

    @jakarta.persistence.Id
    @Column(name = "ACCITEMCODE", length = 10)
    private String accitemcode;

    @jakarta.persistence.Id
    @Column(name = "EFFDATE", length = 17)
    private String effdate;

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
        private Integer runorder;
        private Integer ver;
        private String accitemcode;
        private String effdate;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModify;
        private LocalDateTime dtModify;
    }
}