package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "불완전판매_ROWDATA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ImperfectSalesROWDATA.Id.class)
public class ImperfectSalesROWDATA {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "소속본부코드_수금인", length = 10)
    private String HeadquartersCode;

    @Column(name = "소속지사코드_수금인", length = 10)
    private String BranchCode;

    @Column(name = "소속지점코드_수금인", length = 10)
    private String SubBranchCode;

    @Column(name = "모집자FP코드", length = 20)
    private String recruiterFPCode;

    @Column(name = "수금자FP코드", length = 20)
    private String collectorFPCode;

    @Column(name = "해지사유_IS152", length = 20)
    private String BranchCode_IS152;

    @Column(name = "모집자사원번호", length = 10)
    private String recruiterEmployeeNumber;

    @Column(name = "수금자사원번호", length = 10)
    private String collectorEmployeeNumber;

    @Column(name = "모집자명", length = 30)
    private String recruiterName;

    @Column(name = "수금자명", length = 30)
    private String collectorName;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "최종월도", length = 6)
    private String colUnnamed;

    @Column(name = "납입횟수")
    private Integer colUnnamed2;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "소멸해지일자", length = 8)
    private String DateValue;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "해지세부사유", length = 100)
    private String colUnnamed3;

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
        private String policyNumber;
    }
}