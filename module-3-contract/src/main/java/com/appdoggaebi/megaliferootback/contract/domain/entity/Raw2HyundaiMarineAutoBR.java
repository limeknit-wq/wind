package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;

@Entity
@Table(name = "RAW2_현대해상_자동차비례")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HyundaiMarineAutoBR.Id.class)
public class Raw2HyundaiMarineAutoBR {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "취급자", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수당")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "개시일", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "자동차번호", length = 50)
    private String autoNumber;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "영수일", length = 10)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "수당적용보험료")
    private Long Premium2;

    @jakarta.persistence.Id
    @Column(name = "처리구분", length = 50)
    private String processingCategory;

    @jakarta.persistence.Id
    @Column(name = "수납방법", length = 50)
    private String collection;

    @jakarta.persistence.Id
    @Column(name = "집중관리계약여부", length = 50)
    private String ManagementContractYn;

    @jakarta.persistence.Id
    @Column(name = "성과미지급", length = 10)
    private String performancePayment;

    @jakarta.persistence.Id
    @Column(name = "자동차공동인수", length = 10)
    private String auto;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String contractNumber;
        private String colUnnamed;
        private Long colUnnamed2;
        private String colUnnamed3;
        private String contractorName;
        private String autoNumber;
        private Long Premium;
        private String colUnnamed4;
        private String productName;
        private Long Premium2;
        private String processingCategory;
        private String collection;
        private String ManagementContractYn;
        private String performancePayment;
        private String auto;
        private Integer installment;
    }
}