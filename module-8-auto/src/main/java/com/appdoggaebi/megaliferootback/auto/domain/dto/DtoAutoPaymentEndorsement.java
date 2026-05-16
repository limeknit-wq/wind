package com.appdoggaebi.megaliferootback.auto.domain.dto;

import lombok.Data;

/**
 * 수납/배서현황 통합 DTO
 * MegaNet select_carSUAndBS_split.jsp 응답 컬럼 기반
 */
@Data
public class DtoAutoPaymentEndorsement {

    // 구분 (수납/배서)
    private String paymentType;

    // 계약마스터 필드
    private Long contractNumber;
    private String vehicleNumber;
    private String insuredName;
    private String insuranceCompanyCode;
    private String insuranceCompanyName;
    private String insuranceType;         // 보험종목명
    private String contractorName;
    private String policyNumber;
    private String contractDate;
    private String insuranceStartDate;
    private String insuranceEndDate;
    private String objectCategory;        // 물건구분

    // 수납/배서 공통
    private String receiptDate;           // 영수일자
    private Integer installment;          // 회차
    private Long premium;                 // 보험료

    // 수납 전용
    private String receiptCategory;       // 수납구분 (수납일 때)

    // 배서 전용
    private String endorsementCategory;   // 배서구분 (배서일 때)

    // 조직 enrichment
    private String collectionEmployeeCode;
    private String collectionEmployeeName;
    private String designEmployeeCode;
    private String designEmployeeName;
    private String businessUnitName;
    private String headquartersName;
    private String branchName;
    private String centerName;
    private String teamName;
}
