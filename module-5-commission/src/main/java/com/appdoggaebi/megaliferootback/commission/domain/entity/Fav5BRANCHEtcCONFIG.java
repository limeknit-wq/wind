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
@Table(name = "FAV5_BRANCH_ETC_CONFIG")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5BRANCHEtcCONFIG.Id.class)
public class Fav5BRANCHEtcCONFIG {

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "GNR_RATE", precision = 10, scale = 4)
    private BigDecimal gnrRate;

    @jakarta.persistence.Id
    @Column(name = "GNR_RETURN_RATE", precision = 10, scale = 4)
    private BigDecimal gnrReturnRate;

    @jakarta.persistence.Id
    @Column(name = "ONE_RATE", precision = 10, scale = 4)
    private BigDecimal oneRate;

    @jakarta.persistence.Id
    @Column(name = "ONE_RETURN_RATE", precision = 10, scale = 4)
    private BigDecimal oneReturnRate;

    @jakarta.persistence.Id
    @Column(name = "APPLY_DATE", length = 8)
    private String applyDate;

    @jakarta.persistence.Id
    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @jakarta.persistence.Id
    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @jakarta.persistence.Id
    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @jakarta.persistence.Id
    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "자동차상세구분", length = 10)
    private String autoDetailType;

    @Column(name = "CAR_RATE", precision = 10, scale = 4)
    private BigDecimal carRate;

    @Column(name = "CAR_RETURN_RATE", precision = 10, scale = 4)
    private BigDecimal carReturnRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String cdDept;
        private BigDecimal gnrRate;
        private BigDecimal gnrReturnRate;
        private BigDecimal oneRate;
        private BigDecimal oneReturnRate;
        private String applyDate;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModify;
        private LocalDateTime dtModify;
    }
}