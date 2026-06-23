package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_예외처리_지급_마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayExceptionProcessingPaymentMaster.Id.class)
public class PayExceptionProcessingPaymentMaster {

    @jakarta.persistence.Id
    @Column(name = "항목코드")
    private Integer itemCode;

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "항목구분", length = 5)
    private String itemCategory;

    @jakarta.persistence.Id
    @Column(name = "수당항목명", length = 80)
    private String ItemName;

    @Column(name = "지급일자", length = 8)
    private String paymentDate2;

    @Column(name = "비고", length = 300)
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
        private Integer itemCode;
        private String performanceMonth;
        private String itemCategory;
        private String ItemName;
    }
}