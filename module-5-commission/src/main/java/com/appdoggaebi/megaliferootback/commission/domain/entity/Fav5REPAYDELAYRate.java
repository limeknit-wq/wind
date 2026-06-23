package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV5_REPAY_DELAY_RATE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Fav5REPAYDELAYRate {

    @Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "GNR_RATE", precision = 10, scale = 4)
    private BigDecimal gnrRate;

    @Column(name = "GNR_RETURN_RATE", precision = 10, scale = 4)
    private BigDecimal gnrReturnRate;

    @Column(name = "ONETIME_RATE", precision = 10, scale = 4)
    private BigDecimal onetimeRate;

    @Column(name = "APPLY_REORG", length = 6)
    private String applyReorg;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}