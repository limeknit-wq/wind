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
@Table(name = "FAV4_INTRO_NEWCOMER_PAY_TABLE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav4INTRONEWCOMERPayTABLE.Id.class)
public class Fav4INTRONEWCOMERPayTABLE {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "ACCITEMCODE", length = 10)
    private String accitemcode;

    @jakarta.persistence.Id
    @Column(name = "CD_PAYTYPE", length = 10)
    private String cdPaytype;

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
        private Long seqno;
        private String cdDept;
        private String accitemcode;
        private String cdPaytype;
    }
}