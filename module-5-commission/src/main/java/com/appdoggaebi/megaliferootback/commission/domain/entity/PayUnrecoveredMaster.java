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
@Table(name = "Pay_미환수마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PayUnrecoveredMaster {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "지급년월", length = 6)
    private String payment;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "전월금액")
    private Long previousMonthAmount;

    @Column(name = "환수금액")
    private Long refundAmount;

    @Column(name = "당월금액")
    private Long currentMonthAmount;

    @Column(name = "비고", length = 255)
    private String remarks;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

}