package com.appdoggaebi.megaliferootback.commission.domain.dto;

import lombok.Data;

/**
 * 지급수수료설계사별현황 — SP P_지급_수수료현황_사원 결과 1행.
 * <p>
 * 메인: 지급_사업단계약업로드 INNER JOIN 사원마스터V (조직필터 + 조직명).
 * 초회/유지/환수/팀장/지점장/본부장수수료는 수수료상세_사원(또는 _메가리치)에서
 * 보험사코드=제휴사 AND 증권번호 AND SEQNO=정산월초 매칭으로 수수료명별 피벗.
 * <p>
 * 필드명은 프론트 1_ByAgent.tsx columns key 와 정확히 일치한다.
 */
@Data
public class Dto1_PaymentByAgent {

    private String employeeCode;                  // 사원코드
    private String employeeName;                  // 사원명 (사원마스터V)
    private String contractDate;                  // 계약일자
    private String insuranceCompanyName;          // 보험사명 (SY_HRCODE IS01)
    private String policyNumber;                  // 증권번호
    private String productInsuranceType;          // 상품종류
    private String productCategory;               // 보종
    private String paymentMethod;                 // 납입방법
    private String productName;                   // 상품명
    private String vehicleNumber;                 // 차량번호
    private String contractor;                    // 계약자
    private String insured;                       // 피보험자
    private Integer paidPremium;                  // 보험료
    private Integer convertedPremium;             // 환산보험료
    private Integer installment;                  // 납입회차
    private String paymentType;                   // 납입구분
    private String receiptDate;                   // 영수일자
    private Long paidCommission;                  // 지급수수료 = 초회+유지+환수
    private Long incentiveAmount;                 // 시책금액
    private Long teamLeaderCommission;            // 팀장수수료
    private Long branchLeaderCommission;          // 지점장수수료
    private Long headquartersLeaderCommission;    // 본부장수수료
    private String headquartersName;              // 본부명 (사원마스터V)
    private String subBranchName;                 // 지점명 (사원마스터V)
    private String centerName;                    // 센터(팀)명 (사원마스터V)
    private String teamName;                      // 팀명 (사원마스터V, 프론트 컬럼엔 없음)
}
