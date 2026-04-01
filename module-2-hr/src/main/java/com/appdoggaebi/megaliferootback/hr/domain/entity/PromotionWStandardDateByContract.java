package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "Promotion_w_기준일자별계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PromotionWStandardDateByContract.Id.class)
public class PromotionWStandardDateByContract {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 8)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "유예기간_여부", length = 1)
    private String Yn;

    @Column(name = "계약건수")
    private Integer contractCount;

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
        private String employeeCode;
        private Integer seq;
        private String startDate;
        private String endDate;
    }
}