package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
@Table(name = "Pay_예외처리_지급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PayExceptionProcessingPayment {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "항목코드")
    private Integer itemCode;

    @Column(name = "금액")
    private Long amount;

    @Column(name = "등록구분", length = 10)
    private String registrationCategory;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}