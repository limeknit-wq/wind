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
@Table(name = "FAV5_PAYRATE_OLDTABLE_F02")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5PAYRATEOLDTABLEF02.Id.class)
public class Fav5PAYRATEOLDTABLEF02 {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "CD_PREMIUM", length = 10)
    private String cdPremium;

    @jakarta.persistence.Id
    @Column(name = "LIF_FIR_GB", length = 10)
    private String lifFirGb;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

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
        private String accyymm;
        private String cdDept;
        private String cdPremium;
        private String lifFirGb;
        private Long seqno;
    }
}