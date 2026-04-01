package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_DashBoard_직책별월별재직")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyDashBoardJChByMonthlyJJ.Id.class)
public class SyDashBoardJChByMonthlyJJ {

    @jakarta.persistence.Id
    @Column(name = "집계일자", length = 8)
    private String summaryDateValue;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "직책", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "월도", length = 10)
    private String colUnnamed2;

    @Column(name = "월구분")
    private Integer monthType;

    @Column(name = "재적", length = 10)
    private String colUnnamed3;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String summaryDateValue;
        private String subBranchCode;
        private String colUnnamed;
        private String colUnnamed2;
    }
}