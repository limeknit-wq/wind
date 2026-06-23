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
@Table(name = "RAW2_미래에셋생명_부활")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MiraeAssetLifeBH.Id.class)
public class Raw2MiraeAssetLifeBH {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감월도", length = 10)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 50)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집대리점", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "모집대리점명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "부활대리점코드", length = 10)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "미유지환수월", length = 10)
    private String MaintenanceRefund;

    @jakarta.persistence.Id
    @Column(name = "계약일", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "부활회차")
    private Integer Installment;

    @jakarta.persistence.Id
    @Column(name = "최종납입회차")
    private Integer lastPaymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "분급회차")
    private Integer Installment2;

    @jakarta.persistence.Id
    @Column(name = "환산성적")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "효율성적")
    private Long Rate;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "우수GA수수료")
    private Long gACommissionAlt;

    @jakarta.persistence.Id
    @Column(name = "GA관리수수료")
    private Long gAManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "GA운영수수료")
    private Long gACommission;

    @jakarta.persistence.Id
    @Column(name = "부활성과수수료")
    private Long performanceCommissionAlt;

    @jakarta.persistence.Id
    @Column(name = "부활환산성적")
    private Long conversionAlt;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String closing;
        private String recruiterCode;
        private String policyNumber;
        private String colUnnamed;
        private String Name;
        private String Code;
        private String MaintenanceRefund;
        private String contract;
        private Integer Installment;
        private Integer lastPaymentInstallment;
        private String contractorName;
        private Integer Installment2;
        private Long conversion;
        private Long Rate;
        private Long performanceCommission;
        private Long contractManagementCommission;
        private Long gACommissionAlt;
        private Long gAManagementCommission;
        private Long gACommission;
        private Long performanceCommissionAlt;
        private Long conversionAlt;
    }
}