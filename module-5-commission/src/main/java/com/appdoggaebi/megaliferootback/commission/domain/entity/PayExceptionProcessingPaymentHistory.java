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
@Table(name = "Pay_예외처리_지급_이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayExceptionProcessingPaymentHistory.Id.class)
public class PayExceptionProcessingPaymentHistory {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "항목코드")
    private Integer itemCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "금액")
    private Long amount;

    @jakarta.persistence.Id
    @Column(name = "등록구분", length = 10)
    private String registrationCategory;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 500)
    private String remarks;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @jakarta.persistence.Id
    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @jakarta.persistence.Id
    @Column(name = "작업내용", length = 300)
    private String Content;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String employeeCode;
        private Integer itemCode;
        private Long serialNumber;
        private Long amount;
        private String registrationCategory;
        private String remarks;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
        private String modifyEmployeeCode;
        private LocalDateTime modifyDate;
        private String Content;
    }
}