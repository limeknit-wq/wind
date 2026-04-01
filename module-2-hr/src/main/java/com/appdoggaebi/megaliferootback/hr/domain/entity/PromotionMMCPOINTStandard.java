package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Promotion_MMC_Point기준")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PromotionMMCPOINTStandard.Id.class)
public class PromotionMMCPOINTStandard {

    @jakarta.persistence.Id
    @Column(name = "영업개시월시작", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "영업개시월종료", length = 6)
    private String colUnnamed2;

    @Column(name = "MMC_Point")
    private Long mmcPoint;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String colUnnamed2;
    }
}