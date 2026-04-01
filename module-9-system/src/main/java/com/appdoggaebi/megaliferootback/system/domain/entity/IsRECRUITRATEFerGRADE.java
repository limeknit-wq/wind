package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_RECRUITRATE_FER_GRADE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsRECRUITRATEFerGRADE.Id.class)
public class IsRECRUITRATEFerGRADE {

    @jakarta.persistence.Id
    @Column(name = "GR_COMPANY", length = 10)
    private String grCompany;

    @jakarta.persistence.Id
    @Column(name = "CD_YEAR", length = 10)
    private String cdYear;

    @Column(name = "RECR_RATE", precision = 10, scale = 6)
    private BigDecimal recrRate;

    @Column(name = "CAMP_RATE", precision = 10, scale = 6)
    private BigDecimal campRate;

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
        private String grCompany;
        private String cdYear;
    }
}