package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_BANKBOOK_BALANCE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiBANKBOOKBALANCE.Id.class)
public class FiBANKBOOKBALANCE {

    @jakarta.persistence.Id
    @Column(name = "DT_ENTRY", length = 8)
    private String dtEntry;

    @jakarta.persistence.Id
    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "BANKNAME", length = 30)
    private String bankname;

    @Column(name = "DEPOSIT_KIND", length = 20)
    private String depositKind;

    @Column(name = "PRE_BALANCE")
    private Long preBalance;

    @Column(name = "IM_AMOUNT")
    private Long imAmount;

    @Column(name = "EX_AMOUNT")
    private Long exAmount;

    @Column(name = "CUR_BALANCE")
    private Long curBalance;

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
        private String dtEntry;
        private String accountnum;
    }
}