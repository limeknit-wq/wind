package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_ACCOUNTMASTER")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsACCOUNTMASTER {

    @Id
    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "BANKNM", length = 30)
    private String banknm;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "OPENDT", length = 8)
    private String opendt;

    @Column(name = "CLOSEDT", length = 8)
    private String closedt;

    @Column(name = "BIGO", length = 50)
    private String bigo;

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

}