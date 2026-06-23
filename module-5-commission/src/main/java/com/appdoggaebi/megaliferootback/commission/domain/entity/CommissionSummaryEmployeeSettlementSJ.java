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
@Table(name = "수수료집계_사원정산성적")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CommissionSummaryEmployeeSettlementSJ {

    @Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "본부코드", length = 15)
    private String headquartersCode;

    @Column(name = "지사코드", length = 15)
    private String branchCode;

    @Column(name = "지점코드", length = 15)
    private String subBranchCode;

    @Column(name = "센터코드", length = 15)
    private String centerCode;

    @Column(name = "팀코드", length = 15)
    private String teamCode;

    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Column(name = "신계약성적")
    private Long Contract;

    @Column(name = "환수성적")
    private Long refund;

    @Column(name = "부활성적")
    private Long colUnnamed;

    @Column(name = "정산성적")
    private Long settlement;

    @Column(name = "월납생보인보장성")
    private Long colUnnamed2;

    @Column(name = "월납손보인보장성")
    private Long colUnnamed3;

    @Column(name = "월납생보연금성")
    private Long colUnnamed4;

    @Column(name = "월납생보저축성")
    private Long colUnnamed5;

    @Column(name = "성적구분", length = 10)
    private String Category;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

}