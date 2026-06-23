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
@Table(name = "Pay_지급수수료_특별신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PayPaymentCommissionTByApplication {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "지급년월", length = 6)
    private String payment;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "수수료코드", length = 10)
    private String commissionCode;

    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @Column(name = "신청구분", length = 10)
    private String applicationCategory;

    @Column(name = "신청금액")
    private Long applicationAmount;

    @Column(name = "작업구분", length = 10)
    private String workType;

    @Column(name = "마감여부", length = 1)
    private String closingYn;

    @Column(name = "관리자코드", length = 10)
    private String managerCode;

    @Column(name = "관리자승인일자", length = 8)
    private String managerApprovalDate;

    @Column(name = "취소관리자코드", length = 10)
    private String managerCodeAlt;

    @Column(name = "관리자취소일자", length = 8)
    private String managerDateValue;

    @Column(name = "품의내용", length = 200)
    private String Content;

    @Column(name = "처리내용", length = 1000)
    private String processingContent;

    @Column(name = "반영내용", length = 1000)
    private String Content2;

    @Column(name = "비고", length = 200)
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