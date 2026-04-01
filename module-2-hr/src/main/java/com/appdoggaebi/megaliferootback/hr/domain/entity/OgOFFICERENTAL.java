package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "OG_OFFICE_RENTAL")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OgOFFICERENTAL.Id.class)
public class OgOFFICERENTAL {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "DT_RENTSTART", length = 6)
    private String dtRentstart;

    @Column(name = "DT_RENTEND", length = 6)
    private String dtRentend;

    @Column(name = "DEPOSIT_AMT")
    private Long depositAmt;

    @Column(name = "RENTAL_AMT")
    private Long rentalAmt;

    @Column(name = "MAINTN_AMT")
    private Long maintnAmt;

    @Column(name = "FURNITURE_AMT")
    private Long furnitureAmt;

    @Column(name = "INTERIOR_AMT")
    private Long interiorAmt;

    @Column(name = "CVTMON_AMT")
    private Long cvtmonAmt;

    @Column(name = "GOAL_TOTAL")
    private Long goalTotal;

    @Column(name = "NEXTMON_AMT")
    private Long nextmonAmt;

    @Column(name = "RENT_STATE", length = 10)
    private String rentState;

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
        private Long seqno;
        private String cdBranch;
        private String isrcorpcd;
        private String dtRentstart;
    }
}