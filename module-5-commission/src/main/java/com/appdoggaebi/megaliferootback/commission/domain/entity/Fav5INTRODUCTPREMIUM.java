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
@Table(name = "FAV5_INTRODUCT_PREMIUM")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5INTRODUCTPREMIUM.Id.class)
public class Fav5INTRODUCTPREMIUM {

    @jakarta.persistence.Id
    @Column(name = "DP_CD_DEPT", length = 10)
    private String dpCdDept;

    @jakarta.persistence.Id
    @Column(name = "DP_NO_EMP", length = 10)
    private String dpNoEmp;

    @jakarta.persistence.Id
    @Column(name = "NC_CD_DEPT", length = 10)
    private String ncCdDept;

    @jakarta.persistence.Id
    @Column(name = "NC_NO_EMP", length = 10)
    private String ncNoEmp;

    @jakarta.persistence.Id
    @Column(name = "PAY_YYMM", length = 6)
    private String payYymm;

    @Column(name = "CD_PAYTYPE", length = 10)
    private String cdPaytype;

    @Column(name = "PAY_MONTH", length = 10)
    private String payMonth;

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
        private String dpCdDept;
        private String dpNoEmp;
        private String ncCdDept;
        private String ncNoEmp;
        private String payYymm;
    }
}