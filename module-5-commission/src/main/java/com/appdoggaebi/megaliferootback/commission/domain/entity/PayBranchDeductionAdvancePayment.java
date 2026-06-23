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
@Table(name = "Pay_지사공제선지급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayBranchDeductionAdvancePayment.Id.class)
public class PayBranchDeductionAdvancePayment {

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "작업년도", length = 10)
    private String Year;

    @Column(name = "지급일자", length = 10)
    private String paymentDate2;

    @Column(name = "선지급금")
    private Long advancePayment;

    @Column(name = "세전세후", length = 10)
    private String colUnnamed;

    @Column(name = "상태", length = 10)
    private String status;

    @Column(name = "선지급1월")
    private Long advancePayment1;

    @Column(name = "선지급2월")
    private Long advancePayment2;

    @Column(name = "선지급3월")
    private Long advancePayment3;

    @Column(name = "선지급4월")
    private Long advancePayment4;

    @Column(name = "선지급5월")
    private Long advancePayment5;

    @Column(name = "선지급6월")
    private Long advancePayment6;

    @Column(name = "선지급7월")
    private Long advancePayment7;

    @Column(name = "선지급8월")
    private Long advancePayment8;

    @Column(name = "선지급9월")
    private Long advancePayment9;

    @Column(name = "선지급10월")
    private Long advancePayment10;

    @Column(name = "선지급11월")
    private Long advancePayment11;

    @Column(name = "선지급12월")
    private Long advancePayment12;

    @Column(name = "남은금액")
    private Long Amount;

    @Column(name = "비고", length = 200)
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
        private String storeCode;
        private String employeeCode;
        private String Year;
    }
}