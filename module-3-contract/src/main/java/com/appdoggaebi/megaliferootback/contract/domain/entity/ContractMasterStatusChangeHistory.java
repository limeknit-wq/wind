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
import java.time.LocalDateTime;

@Entity
@Table(name = "계약마스터_상태변경이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMasterStatusChangeHistory.Id.class)
public class ContractMasterStatusChangeHistory {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "이전_원보험료")
    private Long OriginalPremium;

    @jakarta.persistence.Id
    @Column(name = "이전_실보험료")
    private Long ActualPremium;

    @jakarta.persistence.Id
    @Column(name = "이전_월납P")
    private Long MonthlyPremium;

    @jakarta.persistence.Id
    @Column(name = "이전_월납환산P")
    private Long MonthlyConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "이후_원보험료")
    private Long OriginalPremium2;

    @jakarta.persistence.Id
    @Column(name = "이후_실보험료")
    private Long ActualPremium2;

    @jakarta.persistence.Id
    @Column(name = "이후_월납P")
    private Long MonthlyPremium2;

    @jakarta.persistence.Id
    @Column(name = "이후_월납환산P")
    private Long MonthlyConvertedPremium2;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "단체증권번호", length = 100)
    private String groupPolicyNumber;

    @Column(name = "이전_최종납입회차")
    private Long LastPaymentInstallment;

    @Column(name = "이전_최종납입일", length = 8)
    private String LastPaymentDate;

    @Column(name = "이전_최종납입월도", length = 8)
    private String LastPaymentMonth;

    @Column(name = "이전_계약상태", length = 50)
    private String ContractStatus;

    @Column(name = "이전_계약상태_원수사", length = 50)
    private String ContractStatusInsurer;

    @Column(name = "이전_계약상태_지사", length = 50)
    private String ContractStatusBranch;

    @Column(name = "이전_계약상세상태", length = 50)
    private String ContractDetailStatus;

    @Column(name = "이전_보험사환산P_1차년도")
    private Long InsurerConvertedP1stYear;

    @Column(name = "이전_보험사환산P_2차년도")
    private Long InsurerConvertedP2ndYear;

    @Column(name = "이전_보험사환산P_3차년도")
    private Long InsurerConvertedP3rdYear;

    @Column(name = "이전_환산P_1차년도")
    private Long ConvertedP1stYear;

    @Column(name = "이전_환산P_2차년도")
    private Long ConvertedP2ndYear;

    @Column(name = "이전_환산P_3차년도")
    private Long ConvertedP3rdYear;

    @Column(name = "이전_MC_1차년도")
    private Long Mc1stYear;

    @Column(name = "이전_MC_2차년도")
    private Long Mc2ndYear;

    @Column(name = "이전_MC_3차년도")
    private Long Mc3rdYear;

    @Column(name = "이후_최종납입회차")
    private Long LastPaymentInstallment2;

    @Column(name = "이후_최종납입일", length = 8)
    private String LastPaymentDate2;

    @Column(name = "이후_최종납입월도", length = 8)
    private String LastPaymentMonth2;

    @Column(name = "이후_계약상태", length = 50)
    private String ContractStatus2;

    @Column(name = "이후_계약상태_원수사", length = 50)
    private String ContractStatusInsurer2;

    @Column(name = "이후_계약상태_지사", length = 50)
    private String ContractStatusBranch2;

    @Column(name = "이후_계약상세상태", length = 50)
    private String ContractDetailStatus2;

    @Column(name = "이후_보험사환산P_1차년도")
    private Long InsurerConvertedP1stYear2;

    @Column(name = "이후_보험사환산P_2차년도")
    private Long InsurerConvertedP2ndYear2;

    @Column(name = "이후_보험사환산P_3차년도")
    private Long InsurerConvertedP3rdYear2;

    @Column(name = "이후_환산P_1차년도")
    private Long ConvertedP1stYear2;

    @Column(name = "이후_환산P_2차년도")
    private Long ConvertedP2ndYear2;

    @Column(name = "이후_환산P_3차년도")
    private Long ConvertedP3rdYear2;

    @Column(name = "이후_MC_1차년도")
    private Long Mc1stYear2;

    @Column(name = "이후_MC_2차년도")
    private Long Mc2ndYear2;

    @Column(name = "이후_MC_3차년도")
    private Long Mc3rdYear2;

    @Column(name = "작업일자", length = 8)
    private String workDate;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private Long OriginalPremium;
        private Long ActualPremium;
        private Long MonthlyPremium;
        private Long MonthlyConvertedPremium;
        private Long OriginalPremium2;
        private Long ActualPremium2;
        private Long MonthlyPremium2;
        private Long MonthlyConvertedPremium2;
        private LocalDateTime registerDate;
    }
}