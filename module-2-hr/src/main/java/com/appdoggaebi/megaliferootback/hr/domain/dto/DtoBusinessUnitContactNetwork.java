package com.appdoggaebi.megaliferootback.hr.domain.dto;

import lombok.Data;

/**
 * 사업단연락망 DTO (insaorg:OrgCmpPgm_s1)
 * 25 columns matching Fiddler response
 */
@Data
public class DtoBusinessUnitContactNetwork {

    private String businessUnitName;  // 사업단명
    private String headquartersName;  // 본부명
    private String branchName;        // 지점명
    private String centerTeam;        // 센터팀
    private String name;              // 성명
    private String employmentStatus;  // 재직구분
    private String mobile;            // 휴대폰
    private String phoneNumber;       // 전화번호
    private String email;             // 이메일
    private String fax;               // 팩스
    private String directStoreCode;   // 직상점포코드
    private Integer serialNumber;     // 일련번호
    private String employeeCode;      // 담당사원코드
    private String accounting;        // 회계
    private String hr;                // 인사
    private String commission;        // 수수료
    private String contract;          // 계약
    private String complaint;         // 민원
    private String compliance;        // 준법
    private String guarantee;         // 보증
    private String remarks;           // 비고
    private String registerEmployeeCode;  // 등록사원코드
    private String registerDate;      // 등록일자
    private String modifyEmployeeCode;    // 수정사원코드
    private String modifyDate;        // 수정일자
}
