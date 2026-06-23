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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV4_USERDEFINE_PAY_TABLE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav4USERDEFINEPayTABLE.Id.class)
public class Fav4USERDEFINEPayTABLE {

    @jakarta.persistence.Id
    @Column(name = "SUB_SEQNO")
    private Long subSeqno;

    @jakarta.persistence.Id
    @Column(name = "MAIN_SEQNO")
    private Long mainSeqno;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "S_PAIDTIMES")
    private Integer sPaidtimes;

    @Column(name = "E_PAIDTIMES")
    private Integer ePaidtimes;

    @Column(name = "S_AMOUNT")
    private Long sAmount;

    @Column(name = "E_AMOUNT")
    private Long eAmount;

    @Column(name = "OPER_FIELD1", length = 1)
    private String operField1;

    @Column(name = "OPER_VALUE1", precision = 18, scale = 4)
    private BigDecimal operValue1;

    @Column(name = "OPER_FIELD2", length = 1)
    private String operField2;

    @Column(name = "OPER_VALUE2", precision = 18, scale = 4)
    private BigDecimal operValue2;

    @Column(name = "ARITHDESC", length = 100)
    private String arithdesc;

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
        private Long subSeqno;
        private Long mainSeqno;
        private String isrcorpcd;
    }
}