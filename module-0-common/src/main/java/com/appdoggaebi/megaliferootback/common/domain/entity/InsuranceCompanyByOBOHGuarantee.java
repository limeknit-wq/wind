package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "보험사별_입보_이행보증")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(InsuranceCompanyByOBOHGuarantee.Id.class)
public class InsuranceCompanyByOBOHGuarantee {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 30)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "영업보증_시작일", length = 8)
    private String Guarantee;

    @Column(name = "영업보증_종료일", length = 8)
    private String Guarantee2;

    @Column(name = "영업보증_가입금액")
    private Long Guarantee_Amount;

    @Column(name = "영업보증_갱신일", length = 8)
    private String Guarantee3;

    @Column(name = "영업보증_보험료")
    private Long Guarantee_Premium;

    @Column(name = "이행보증_시작일", length = 8)
    private String Guarantee4;

    @Column(name = "이행보증_종료일", length = 8)
    private String Guarantee5;

    @Column(name = "이행보증_가입금액")
    private Long Guarantee_Amount2;

    @Column(name = "이행보증_갱신일", length = 8)
    private String Guarantee6;

    @Column(name = "이행보증_보험료")
    private Long Guarantee_Premium2;

    @Column(name = "이행보증_상태", length = 20)
    private String Guarantee_Status;

    @Column(name = "비고", length = 1000)
    private String remarks;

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
        private String insuranceCompanyCode;
        private String Guarantee;
    }
}