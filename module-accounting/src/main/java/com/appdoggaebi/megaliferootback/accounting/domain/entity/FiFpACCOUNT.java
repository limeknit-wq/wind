package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "FI_FP_ACCOUNT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class FiFpACCOUNT {

    @Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "BANKNM", length = 30)
    private String banknm;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "ACCTARGETYN", length = 1)
    private String acctargetyn;

    @Column(name = "DIVTARGETYN", length = 1)
    private String divtargetyn;

    @Column(name = "STANDARDYN", length = 1)
    private String standardyn;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}