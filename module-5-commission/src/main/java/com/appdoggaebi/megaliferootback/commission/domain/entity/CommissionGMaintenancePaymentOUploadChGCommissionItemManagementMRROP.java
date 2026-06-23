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
@Table(name = "수수료기유지지급액업로드_추가수수료항목관리_미래라이프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CommissionGMaintenancePaymentOUploadChGCommissionItemManagementMRROP {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "본부코드", length = 15)
    private String headquartersCode;

    @Column(name = "수수료기준항목", length = 50)
    private String commissionStandardItem;

    @Column(name = "수수료매칭항목", length = 50)
    private String commissionItem;

    @Column(name = "사용여부", length = 1)
    private String useYn;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}