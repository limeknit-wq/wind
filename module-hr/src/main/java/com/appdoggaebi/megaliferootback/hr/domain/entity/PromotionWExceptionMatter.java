package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "Promotion_w_예외사항")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PromotionWExceptionMatter.Id.class)
public class PromotionWExceptionMatter {

    @jakarta.persistence.Id
    @Column(name = "적용년도", length = 4)
    private String Year;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 2)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "예외시작일자", length = 8)
    private String exceptionStartDate;

    @jakarta.persistence.Id
    @Column(name = "예외종료일자", length = 8)
    private String exceptionEndDate;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String Year;
        private String category;
        private String employeeCode;
        private String exceptionStartDate;
        private String exceptionEndDate;
    }
}