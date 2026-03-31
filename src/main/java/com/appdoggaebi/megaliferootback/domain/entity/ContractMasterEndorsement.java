package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "계약마스터_배서")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ContractMasterEndorsement {

    @Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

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

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "계약코드")
    private ContractMaster contractMaster;
}
