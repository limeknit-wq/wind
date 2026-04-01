package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_자기계약_마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskJGContractMaster.Id.class)
public class RiskJGContractMaster {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "모집직상점포", length = 10)
    private String DirectStore;

    @Column(name = "전전월비율_건수", precision = 6, scale = 1)
    private BigDecimal twoMonthsAgoPreviousMonthRate_Count;

    @Column(name = "전전월비율_보험료", precision = 6, scale = 1)
    private BigDecimal twoMonthsAgoPreviousMonthRate_Premium;

    @Column(name = "전월비율_건수", precision = 6, scale = 1)
    private BigDecimal previousMonthRate_Count;

    @Column(name = "전월비율_보험료", precision = 6, scale = 1)
    private BigDecimal previousMonthRate_Premium;

    @Column(name = "당월비율_건수", precision = 6, scale = 1)
    private BigDecimal currentMonthRate_Count;

    @Column(name = "당월비율_보험료", precision = 6, scale = 1)
    private BigDecimal currentMonthRate_Premium;

    @Column(name = "당월신계약_건수")
    private Integer currentMonthContract_Count;

    @Column(name = "당월신계약_보험료")
    private Long currentMonthContract_Premium;

    @Column(name = "생보건수")
    private Integer Count;

    @Column(name = "생보보험료")
    private Long Premium;

    @Column(name = "손보건수")
    private Integer Count2;

    @Column(name = "손보보험료")
    private Long Premium2;

    @Column(name = "총건수")
    private Integer Count3;

    @Column(name = "총보험료")
    private Long Premium3;

    @Column(name = "인사유의자등록여부", length = 1)
    private String RegistrationYn;

    @Column(name = "연속여부_3개월", length = 1)
    private String Yn_3;

    @Column(name = "사유서여부", length = 1)
    private String Yn;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String baseMonth;
        private String recruitEmployeeCode;
    }
}