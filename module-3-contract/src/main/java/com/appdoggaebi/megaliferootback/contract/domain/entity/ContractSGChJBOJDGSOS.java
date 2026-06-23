package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Entity
@Table(name = "계약_수금최종반영자동계산옵션")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ContractSGChJBOJDGSOS {

    @Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "납입회차계산여부", length = 1)
    private String paymentInstallmentYn;

    @Column(name = "입금보험료계산여부", length = 1)
    private String PremiumYn;

    @Column(name = "최종월도계산여부", length = 1)
    private String Yn;

    @Column(name = "수금마감계산여부", length = 1)
    private String ClosingYn;

    @Column(name = "수금마감일자", length = 8)
    private String ClosingDateValue;

    @Column(name = "당월수금마감계산여부", length = 1)
    private String currentMonthClosingYn;

    @Column(name = "당월수금마감일자", length = 8)
    private String currentMonthClosingDateValue;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}