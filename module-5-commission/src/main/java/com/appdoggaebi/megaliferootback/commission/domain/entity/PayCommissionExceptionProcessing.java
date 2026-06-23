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
@Table(name = "Pay_수수료_예외처리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayCommissionExceptionProcessing.Id.class)
public class PayCommissionExceptionProcessing {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "수금사원", length = 20)
    private String collectionEmployee;

    @jakarta.persistence.Id
    @Column(name = "예외구분", length = 10)
    private String exceptionCategory;

    @Column(name = "제휴사코드", length = 20)
    private String partnerCompanyCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "본부코드", length = 20)
    private String headquartersCode;

    @Column(name = "지사코드", length = 20)
    private String branchCode;

    @Column(name = "지점코드", length = 20)
    private String subBranchCode;

    @Column(name = "센터코드", length = 20)
    private String centerCode;

    @Column(name = "팀코드", length = 20)
    private String teamCode;

    @Column(name = "지급구분", length = 50)
    private String paymentType;

    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @Column(name = "지급액")
    private Long paymentAmount;

    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @Column(name = "수수료여부", columnDefinition = "char(1)")
    private String commissionYn;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private Long serialNumber;
        private String collectionEmployee;
        private String exceptionCategory;
    }
}