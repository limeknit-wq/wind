package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Promotion_w_기준일자")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PromotionWStandardDate.Id.class)
public class PromotionWStandardDate {

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 8)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 8)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "유예기간_여부", length = 1)
    private String Yn;

    @Column(name = "유예기간_사유", length = 200)
    private String colUnnamed;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer seq;
        private String startDate;
        private String endDate;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
    }
}