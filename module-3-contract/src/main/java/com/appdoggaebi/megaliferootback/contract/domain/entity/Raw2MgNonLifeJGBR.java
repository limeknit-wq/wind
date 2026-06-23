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
@Table(name = "RAW2_MG손보_장기비례")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MgNonLifeJGBR.Id.class)
public class Raw2MgNonLifeJGBR {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 50)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "취급자사원번호", length = 50)
    private String EmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "본점코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "성향", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "구증권번호", length = 50)
    private String policyNumberAlt;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 200)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약구분", length = 50)
    private String contractType;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 10)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "보험종기", length = 10)
    private String insurance2;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "계상일자", length = 10)
    private String DateValue2;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "총영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "총수정보험료")
    private Long ModifiedPremium;

    @jakarta.persistence.Id
    @Column(name = "초회수수료")
    private Long firstCommission;

    @jakarta.persistence.Id
    @Column(name = "유지수수료")
    private Long maintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "수금수수료")
    private Long collectionCommission;

    @jakarta.persistence.Id
    @Column(name = "총수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 50)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "사용인명", length = 50)
    private String agentName;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
        private String EmployeeNumber;
        private String Code;
        private String colUnnamed;
        private String policyNumber;
        private String policyNumberAlt;
        private Integer installment;
        private String productCode;
        private String productName;
        private String contractType;
        private String contractStatus;
        private String contractorName;
        private String insurance;
        private String insurance2;
        private String DateValue;
        private String DateValue2;
        private String paymentMethod;
        private Long Premium;
        private Long ModifiedPremium;
        private Long firstCommission;
        private Long maintenanceCommission;
        private Long contractManagementCommission;
        private Long collectionCommission;
        private Long Commission;
        private String recruiterCode;
        private String agentCode;
        private String agentName;
    }
}