package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Promotion_w_계약집계")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PromotionWContractSummary.Id.class)
public class PromotionWContractSummary {

    @jakarta.persistence.Id
    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "도전주차")
    private Integer colUnnamed;

    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "자동_인정계약건수")
    private Integer ContractCount;

    @Column(name = "수기_인정계약건수")
    private Integer ContractCount2;

    @Column(name = "기준일자SEQ")
    private Integer baseDateSeq;

    @Column(name = "w1_대상여부", length = 1)
    private String w1_Yn;

    @Column(name = "w2_대상여부", length = 1)
    private String w2_Yn;

    @Column(name = "w3_대상여부", length = 1)
    private String w3_Yn;

    @Column(name = "집계일자")
    private LocalDateTime summaryDateValue;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String recruitEmployeeCode;
        private Integer colUnnamed;
    }
}