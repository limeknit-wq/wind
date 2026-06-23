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
@Table(name = "FAV4_CAR_PAY_RATE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav4CarPayRate.Id.class)
public class Fav4CarPayRate {

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "PERSON1_RATE", precision = 10, scale = 4)
    private BigDecimal person1Rate;

    @Column(name = "PERSON2_RATE", precision = 10, scale = 4)
    private BigDecimal person2Rate;

    @Column(name = "PERSON3_RATE", precision = 10, scale = 4)
    private BigDecimal person3Rate;

    @Column(name = "BIZ1_RATE", precision = 10, scale = 4)
    private BigDecimal biz1Rate;

    @Column(name = "BIZ2_RATE", precision = 10, scale = 4)
    private BigDecimal biz2Rate;

    @Column(name = "BIZ3_RATE", precision = 10, scale = 4)
    private BigDecimal biz3Rate;

    @Column(name = "SALES_RATE", precision = 10, scale = 4)
    private BigDecimal salesRate;

    @Column(name = "COMM_RATE", precision = 10, scale = 4)
    private BigDecimal commRate;

    @Column(name = "BIKE_RATE", precision = 10, scale = 4)
    private BigDecimal bikeRate;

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
        private String cdDept;
        private String isrcorpcd;
    }
}