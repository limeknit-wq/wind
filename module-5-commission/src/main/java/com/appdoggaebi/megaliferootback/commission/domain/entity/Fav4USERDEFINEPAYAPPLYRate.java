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
@Table(name = "FAV4_USERDEFINE_PAYAPPLY_RATE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Fav4USERDEFINEPAYAPPLYRate {

    @Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @Column(name = "K_PREMIUM")
    private Long kPremium;

    @Column(name = "OPER_FIELD1", length = 1)
    private String operField1;

    @Column(name = "OPER_VALUE1", precision = 18, scale = 4)
    private BigDecimal operValue1;

    @Column(name = "OPER_FIELD2", length = 1)
    private String operField2;

    @Column(name = "OPER_VALUE2", precision = 18, scale = 4)
    private BigDecimal operValue2;

    @Column(name = "RETURN_YN", length = 1)
    private String returnYn;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}