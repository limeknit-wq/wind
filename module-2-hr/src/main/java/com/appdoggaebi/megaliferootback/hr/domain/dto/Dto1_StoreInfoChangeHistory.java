package com.appdoggaebi.megaliferootback.hr.domain.dto;

import lombok.Data;

/**
 * 정보변경이력 DTO — 변경전/변경후를 하나의 행으로 표시
 * MegaNet OrgCmpPgm_history_s2 응답과 매핑
 */
@Data
public class Dto1_StoreInfoChangeHistory {
    private String changeDate;           // 변경일자 (YYYYMMDD)
    // 기본정보
    private String storeName;            // 변경후_점포명
    private String phoneNumber;          // 변경후_전화번호
    private String zipCode;              // 변경후_우편번호
    private String address;              // 변경후_주소
    private String branchManager;        // 변경후_대표자명
    private String mobile;               // 변경후_휴대폰
    // 협회등록정보
    private String registrationYn;       // 변경후_협회등록유무
    private String assocNumber;          // 변경후_협회번호
    private String assocBranchName;      // 변경후_협회지점명
    private String assocRegDate;         // 변경후_협회등록일
    private String assocCancelDate;      // 변경후_협회말소일
    private String assocManager;         // 변경후_협회등록지점장명
    // 수정사원
    private String modifyEmployeeName;   // 수정사원명
}
