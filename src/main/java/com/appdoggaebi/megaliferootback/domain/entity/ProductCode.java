package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "상품코드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ProductCode {

    @Id
    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "일련번호")
    private Integer serialNumber;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "보험사코드")
    private InsuranceCompanyCode insuranceCompanyCode;

    @Column(name = "상품대분류", length = 20)
    private String majorCategory;

    @Column(name = "상품중분류", length = 20)
    private String middleCategory;

    @Column(name = "상품소분류", length = 50)
    private String minorCategory;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "상품액")
    private Integer productAmount;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "판매시작일자", length = 10)
    private String saleStartDate;

    @Column(name = "판매종료일자", length = 10)
    private String saleEndDate;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;
}
