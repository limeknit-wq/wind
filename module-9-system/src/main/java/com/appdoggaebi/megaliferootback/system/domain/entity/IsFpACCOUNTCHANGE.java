package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_FP_ACCOUNT_CHANGE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsFpACCOUNTCHANGE {

    @Id
    @Column(name = "IDX")
    private Long idx;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "ACCOUNT_NO", length = 20)
    private String accountNo;

    @Column(name = "BANK_CD", length = 30)
    private String bankCd;

    @Column(name = "ACCOUNT_OWNER_NM", length = 30)
    private String accountOwnerNm;

    @Column(name = "RELATION", length = 10)
    private String relation;

    @Column(name = "BIGO", length = 1000)
    private String bigo;

    @Column(name = "REG_DATE")
    private LocalDateTime regDate;

    @Column(name = "REG_NO_EMP", length = 10)
    private String regNoEmp;

    @Column(name = "MOD_DATE")
    private LocalDateTime modDate;

    @Column(name = "MOD_NO_EMP", length = 10)
    private String modNoEmp;

    @Column(name = "STATUS_CD", length = 10)
    private String statusCd;

}