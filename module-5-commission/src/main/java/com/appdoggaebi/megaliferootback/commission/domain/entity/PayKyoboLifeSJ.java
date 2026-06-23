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

@Entity
@Table(name = "Pay_교보생명_성적")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayKyoboLifeSJ.Id.class)
public class PayKyoboLifeSJ {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "GAP")
    private Long gap;

    @Column(name = "무효해지GAP")
    private Long GAP;

    @Column(name = "CGAP")
    private Long cgap;

    @Column(name = "부활")
    private Long colUnnamed;

    @Column(name = "CGAP환급")
    private Long cGAP;

    @Column(name = "전월미유지CGAP")
    private Long previousMonthMaintenanceCGAP;

    @Column(name = "NGAP")
    private Long ngap;

    @Column(name = "DGAP")
    private Long dgap;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String headquartersCode;
    }
}