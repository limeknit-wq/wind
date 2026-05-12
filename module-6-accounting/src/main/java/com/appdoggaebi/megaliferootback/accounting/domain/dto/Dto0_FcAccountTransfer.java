package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import lombok.Data;

@Data
public class Dto0_FcAccountTransfer {
    private String performanceDate;   // 업적일자 (업적년월)
    private String paymentDate;       // 지급일자
    private String residentNumber;    // 주민번호
    private String bankCode;          // 은행코드
    private String bankName;          // 은행명
    private String accountNumber;     // 계좌번호
    private String accountHolder;     // 예금주
    private Long preTaxPayment;       // 세전지급액
    private Long incomeTax;           // 소득��
    private Long residentTax;         // 주민세
    private Long amount;              // 금액 (실지급액)
    private String employeeName;      // 사원명
    private String employeeCode;      // 사원코드
    private String employmentStatus;  // 재직구분
    private String businessUnitName;  // 사업단
    private String headquartersName;  // 본부
    private String branchName;        // 지점
    private String centerName;        // 센터(팀)
    private String holdStatus;        // 보류대상
}
