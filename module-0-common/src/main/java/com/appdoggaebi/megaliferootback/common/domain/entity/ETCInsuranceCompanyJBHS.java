package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "ETC_보험사중복합산")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ETCInsuranceCompanyJBHS {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "월납회차")
    private Integer Installment;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "수정보험료")
    private Long modifiedPremium;

    @Column(name = "보험료합계")
    private Long premiumTotal;

    @Column(name = "수정보험료합계")
    private Long modifiedPremiumTotal;

    @Column(name = "총수수료합계")
    private Long CommissionTotal;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}