package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_CUSTOMER")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsCUSTOMER {

    @Id
    @Column(name = "NO_CUSTOMER")
    private Long noCustomer;

    @Column(name = "DELEGATEMPNO", length = 10)
    private String delegatempno;

    @Column(name = "BIRTH_CUSTOMER", length = 6)
    private String birthCustomer;

    @Column(name = "RES_CUSTOMER", length = 15)
    private String resCustomer;

    @Column(name = "NM_CUSTOMER", length = 30)
    private String nmCustomer;

    @Column(name = "TELNO", length = 15)
    private String telno;

    @Column(name = "HPNO", length = 15)
    private String hpno;

    @Column(name = "NM_RESADDR", length = 200)
    private String nmResaddr;

    @Column(name = "NM_RESZIP", length = 6)
    private String nmReszip;

    @Column(name = "JOBNAME", length = 30)
    private String jobname;

    @Column(name = "NM_ITEM", length = 50)
    private String nmItem;

    @Column(name = "JOBTELNO", length = 15)
    private String jobtelno;

    @Column(name = "JOBFAXNO", length = 15)
    private String jobfaxno;

    @Column(name = "NM_JOBADDR", length = 200)
    private String nmJobaddr;

    @Column(name = "NM_JOBZIP", length = 6)
    private String nmJobzip;

    @Column(name = "NM_EMAIL", length = 30)
    private String nmEmail;

    @Column(name = "IM_PHOTO", length = 100)
    private String imPhoto;

    @Column(name = "INTRODUCERNM", length = 30)
    private String introducernm;

    @Column(name = "INTRODUCERTEL", length = 12)
    private String introducertel;

    @Column(name = "BANKNM", length = 30)
    private String banknm;

    @Column(name = "ACCOUNTNUM", length = 30)
    private String accountnum;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "BIGO", length = 4000)
    private String bigo;

    @Column(name = "SEQ_GROUP")
    private Integer seqGroup;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}