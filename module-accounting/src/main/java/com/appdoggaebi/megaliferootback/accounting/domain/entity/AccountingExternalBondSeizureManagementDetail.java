package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "경리_외부채권압류관리_상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AccountingExternalBondSeizureManagementDetail.Id.class)
public class AccountingExternalBondSeizureManagementDetail {

    @jakarta.persistence.Id
    @Column(name = "압류일련번호")
    private Integer seizureSerialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "압류년월", length = 6)
    private String seizureMonth;

    @jakarta.persistence.Id
    @Column(name = "압류구분", length = 3)
    private String seizureType;

    @Column(name = "수수료발생액")
    private Long commissionOccurrenceAmount;

    @Column(name = "당월청구금액")
    private Long currentMonthClaimAmount;

    @Column(name = "당월압류금액")
    private Long currentMonthSeizureAmount;

    @Column(name = "처리일자", length = 8)
    private String processDate;

    @Column(name = "작업구분", length = 8)
    private String workType;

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
        private Integer seizureSerialNumber;
        private String employeeCode;
        private String seizureMonth;
        private String seizureType;
    }
}