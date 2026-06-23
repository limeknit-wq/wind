package com.appdoggaebi.megaliferootback.contract.domain.entity;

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
@Table(name = "계약마스터_배서_GA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ContractMasterEndorsement {

    @Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "계약코드")
    private Integer contractCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @Column(name = "배서구분", length = 100)
    private String endorsementType;

    @Column(name = "배서일자", length = 10)
    private String endorsementDate;

    @Column(name = "수정보험료")
    private Long modifiedPremium;

    @Column(name = "차이보험료")
    private Long differencePremium;

    @Column(name = "이전보험료")
    private Long previousPremium;

    @Column(name = "수정환산")
    private Long modifiedConversion;

    @Column(name = "차이환산")
    private Long differenceConversion;

    @Column(name = "이전환산")
    private Long previousConversion;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "작업자", length = 50)
    private String worker;

    @Column(name = "작업일")
    private LocalDateTime workDate;

}