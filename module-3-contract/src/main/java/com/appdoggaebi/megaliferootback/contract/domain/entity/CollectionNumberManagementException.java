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
@Table(name = "증번관리_예외처리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CollectionNumberManagementException.Id.class)
public class CollectionNumberManagementException {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "제휴사코드", length = 10)
    private String partnerCompanyCode;

    @Column(name = "제휴사명", length = 30)
    private String partnerCompanyName;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "지사코드", length = 10)
    private String branchCode;

    @Column(name = "지점코드", length = 10)
    private String subBranchCode;

    @Column(name = "센터코드", length = 10)
    private String centerCode;

    @Column(name = "팀코드", length = 10)
    private String teamCode;

    @Column(name = "정합성여부", columnDefinition = "char(1)")
    private String Yn;

    @Column(name = "작업완료여부", columnDefinition = "char(1)")
    private String Yn2;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "작업자", length = 10)
    private String worker;

    @Column(name = "작업일자")
    private LocalDateTime workDate;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String performanceMonth;
    }
}