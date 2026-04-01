package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_ISR_LEASE_EQUIPMENT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsIsrLEASEEQUIPMENT {

    @Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "ISRCORPCD", length = 6)
    private String isrcorpcd;

    @Column(name = "MANAGEDNUM", length = 50)
    private String managednum;

    @Column(name = "MODEL", length = 100)
    private String model;

    @Column(name = "PARTNO", length = 10)
    private String partno;

    @Column(name = "SERIALNO", length = 50)
    private String serialno;

    @Column(name = "QUANTITY", length = 5)
    private String quantity;

    @Column(name = "RECEIVEDATE", length = 8)
    private String receivedate;

    @Column(name = "ADDR", length = 100)
    private String addr;

    @Column(name = "REMARK", length = 255)
    private String remark;

    @Column(name = "NO_REGIST", length = 6)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 6)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}