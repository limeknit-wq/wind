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
@Table(name = "Pay_지사분담금관리_마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PayBranchBDGManagementMaster {

    @Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "분담금대상여부", length = 1)
    private String Yn;

    @Column(name = "반영유형", length = 1)
    private String Type;

    @Column(name = "생보분담율", length = 3)
    private String ContributionRate;

    @Column(name = "손보분담율", length = 3)
    private String ContributionRate2;

    @Column(name = "자동차분담율", length = 3)
    private String autoContributionRate;

    @Column(name = "일반분담율", length = 3)
    private String ContributionRate3;

    @Column(name = "구지사분담율", length = 3)
    private String BranchCodeContributionRate;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "비고", length = 300)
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