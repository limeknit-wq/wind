package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "Promotion_w_평가현황")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PromotionWPGStatus2 {

    @Id
    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "도전부문", length = 3)
    private String colUnnamed;

    @Column(name = "도전일자", length = 8)
    private String DateValue;

    @Column(name = "누적성공주차")
    private Integer colUnnamed2;

    @Column(name = "최종집계년월", length = 6)
    private String Summary;

    @Column(name = "청약철회반송", precision = 5, scale = 2)
    private BigDecimal colUnnamed3;

    @Column(name = "유지율2_6응당", precision = 8, scale = 2)
    private BigDecimal maintenanceRate2_6;

    @Column(name = "유지율2_7확정", precision = 8, scale = 2)
    private BigDecimal maintenanceRate2_7;

    @Column(name = "유지율2_13확정", precision = 8, scale = 2)
    private BigDecimal maintenanceRate2_13;

    @Column(name = "최종평가", length = 1)
    private String colUnnamed4;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}