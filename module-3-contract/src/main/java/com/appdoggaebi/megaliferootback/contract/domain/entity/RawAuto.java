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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "RAW_자동차")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawAuto.Id.class)
public class RawAuto {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "소속지점_모집인", length = 10)
    private String SubBranchCode;

    @Column(name = "소속지점_관리인", length = 10)
    private String SubBranchCode_Management;

    @Column(name = "소속팀_모집인", length = 10)
    private String Team;

    @Column(name = "소속팀_관리인", length = 10)
    private String Team_Management;

    @Column(name = "사원번호_모집인", length = 10)
    private String employeeNumber;

    @Column(name = "사원명_모집인", length = 30)
    private String employeeName;

    @Column(name = "사원번호_관리인", length = 10)
    private String employeeNumber_Management;

    @Column(name = "사원명_관리인", length = 30)
    private String employeeName_Management;

    @Column(name = "모집인FP코드", length = 20)
    private String FPCode;

    @Column(name = "관리인FP코드", length = 20)
    private String managementFPCode;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "차량번호", length = 20)
    private String vehicleNumber;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "보험종목", length = 10)
    private String insurance;

    @Column(name = "물건구분", length = 20)
    private String Category;

    @Column(name = "계약자", length = 80)
    private String contractor;

    @Column(name = "피보험자", length = 50)
    private String insured;

    @Column(name = "피보험자코드", length = 20)
    private String insuredCode;

    @Column(name = "영수일자", length = 8)
    private String DateValue;

    @Column(name = "영수금액")
    private Long Amount;

    @Column(name = "책임보험료")
    private Long Premium;

    @Column(name = "임의보험료")
    private Long Premium2;

    @Column(name = "보험시기", length = 8)
    private String insurance2;

    @Column(name = "보험종기", length = 8)
    private String insurance3;

    @Column(name = "영수유형", length = 10)
    private String Type;

    @Column(name = "영수유형코드", length = 10)
    private String TypeCode;

    @Column(name = "인수구분", length = 10)
    private String Category2;

    @Column(name = "결제방법", length = 10)
    private String colUnnamed;

    @Column(name = "업무구분", length = 10)
    private String Category3;

    @Column(name = "업무구분코드", length = 10)
    private String CategoryCode;

    @Column(name = "지사지급율", precision = 10, scale = 4)
    private BigDecimal branchCodePaymentRate;

    @Column(name = "지사지급수수료")
    private Long branchCodePaidCommission;

    @Column(name = "지사공제액")
    private Long branchCodeDeductionAmount;

    @Column(name = "비례수수료")
    private Long Commission;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "수수료합계")
    private Long commissionTotal;

    @Column(name = "물건명", length = 15)
    private String Name;

    @Column(name = "물건명구분코드", length = 10)
    private String NameCategoryCode;

    @Column(name = "물건명구분상세코드", length = 10)
    private String NameCategoryDetailCode;

    @Column(name = "FP지급율I", precision = 10, scale = 4)
    private BigDecimal fPPaymentRateI;

    @Column(name = "FP지급수수료I")
    private Long fPPaidCommissionI;

    @Column(name = "FP지급율II", precision = 10, scale = 4)
    private BigDecimal fPPaymentRateII;

    @Column(name = "FP지급수수료II")
    private Long fPPaidCommissionII;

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
        private String performanceMonth;
        private String storeCode;
        private Long serialNumber;
    }
}