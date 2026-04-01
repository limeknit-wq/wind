package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_보험사VOC민원")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class RiskInsuranceCompanyVOCComplaint {

    @Id
    @Column(name = "접수번호")
    private Integer Number;

    @Column(name = "접수일", length = 8)
    private String colUnnamed;

    @Column(name = "민원구분", length = 10)
    private String complaintCategory;

    @Column(name = "민원유형_대분류", length = 10)
    private String complaintType_Classification;

    @Column(name = "민원유형_소분류", length = 10)
    private String complaintType_Classification2;

    @Column(name = "민원유형_상세사유", length = 100)
    private String complaintType_Detail;

    @Column(name = "민원인", length = 50)
    private String complaint;

    @Column(name = "요청내용", length = 100)
    private String Content;

    @Column(name = "관련사원코드", length = 10)
    private String relatedEmployeeCode;

    @Column(name = "처리결과", length = 10)
    private String processingResult;

    @Column(name = "종결일자", length = 8)
    private String DateValue;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "매칭여부", length = 2)
    private String Yn;

    @Column(name = "비매칭사유", length = 30)
    private String colUnnamed2;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}