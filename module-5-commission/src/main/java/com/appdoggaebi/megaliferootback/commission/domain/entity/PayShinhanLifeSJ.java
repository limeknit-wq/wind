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
@Table(name = "Pay_신한생명_성적")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayShinhanLifeSJ.Id.class)
public class PayShinhanLifeSJ {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "환산성적")
    private Long conversion;

    @Column(name = "환수성적")
    private Long refund;

    @Column(name = "부활성적")
    private Long colUnnamed;

    @Column(name = "승환성적")
    private Long colUnnamed2;

    @Column(name = "정산성적")
    private Long settlement;

    @Column(name = "보장성적")
    private Long colUnnamed3;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String headquartersCode;
    }
}