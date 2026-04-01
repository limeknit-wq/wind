package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_DIVIEDPAY_TOTALAMOUNT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrDIVIEDPAYTOTALAMOUNT.Id.class)
public class BrDIVIEDPAYTOTALAMOUNT {

    @jakarta.persistence.Id
    @Column(name = "PAY_YYMM", length = 6)
    private String payYymm;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "DIVIED_SUM")
    private Long diviedSum;

    @Column(name = "RETURN_SUM")
    private Long returnSum;

    @Column(name = "EXCEPT_SUM")
    private Long exceptSum;

    @Column(name = "PAY_TOTAL")
    private Long payTotal;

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
        private String payYymm;
        private String cdBranch;
        private String noEmp;
    }
}