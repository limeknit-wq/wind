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
@Table(name = "FAV5_STANDARD_PAYRATE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5STANDARDPAYRATE.Id.class)
public class Fav5STANDARDPAYRATE {

    @jakarta.persistence.Id
    @Column(name = "KAPPLY_YYMM", length = 6)
    private String kapplyYymm;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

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
        private String kapplyYymm;
        private Long seqno;
    }
}