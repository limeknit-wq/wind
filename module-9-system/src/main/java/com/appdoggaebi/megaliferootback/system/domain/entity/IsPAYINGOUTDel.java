package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_PAYINGOUT_DEL")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsPAYINGOUTDel {

    @Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "PAYCHASU", length = 3)
    private String paychasu;

    @Column(name = "CD_PAYTYPE", length = 10)
    private String cdPaytype;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

}