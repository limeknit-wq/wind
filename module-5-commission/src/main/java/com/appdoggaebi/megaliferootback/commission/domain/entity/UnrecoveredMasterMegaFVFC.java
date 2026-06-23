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
import java.time.LocalDateTime;

@Entity
@Table(name = "미환수마스터_메가에프_VFC")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(UnrecoveredMasterMegaFVFC.Id.class)
public class UnrecoveredMasterMegaFVFC {

    @jakarta.persistence.Id
    @Column(name = "미환수일자", length = 8)
    private String unrecoveredDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "전일금액")
    private Long previousDayAmount;

    @Column(name = "환수금액")
    private Long refundAmount;

    @Column(name = "당일금액")
    private Long currentDayAmount;

    @Column(name = "비고", length = 255)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String unrecoveredDate;
        private String employeeCode;
        private String headquartersCode;
    }
}