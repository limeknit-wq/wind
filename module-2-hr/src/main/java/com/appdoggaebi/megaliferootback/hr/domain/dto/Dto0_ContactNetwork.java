package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreJMDDORCh;
import lombok.Data;

/**
 * 직무담당 연락망 통합 DTO
 * - Branch: 지점 연락망 (insaorg:OrgCmpPgm_s)
 * - BusinessUnit: 사업단 연락망 (insaorg:OrgCmpPgm_s1)
 */
@Data
public class Dto0_ContactNetwork {

    @Data
    public static class Branch {
        private String businessUnitName;  // 사업단명
        private String headquartersName;  // 본부명
        private String branchName;        // 지점명
        private String centerTeam;        // 센터팀
        private String name;              // 성명
        private String mobile;            // 휴대폰
        private String phoneNumber;       // 전화번호
        private String email;             // 이메일
        private String fax;               // 팩스
        private Integer serialNumber;     // 일련번호
        private String storeCode;         // 점포코드
        private String positionDuty;      // 직책담당업무
        private String remarks;           // 비고
        private String zipCode;           // 우편번호
        private String address;           // 주소
        private String detailAddress;     // 상세주소
        private String registerEmployeeCode;  // 등록사원코드
        private String registerDate;      // 등록일자
        private String modifyEmployeeCode;    // 수정사원코드
        private String modifyDate;        // 수정일자

        public Branch(StoreJMDDORCh entity) {
            this.serialNumber = entity.getSerialNumber();
            this.storeCode = entity.getStoreCode();
            this.positionDuty = entity.getColUnnamed();
            this.name = entity.getName();
            this.mobile = entity.getMobile();
            this.phoneNumber = entity.getPhoneNumber();
            this.fax = entity.getColUnnamed2();
            this.email = entity.getEmail();
            this.remarks = entity.getRemarks();
            this.zipCode = entity.getZipCode();
            this.address = entity.getColUnnamed3();
            this.detailAddress = entity.getDetail();
            this.registerEmployeeCode = entity.getRegisterEmployeeCode();
            this.registerDate = entity.getRegisterDate() != null ? entity.getRegisterDate().toString() : null;
            this.modifyEmployeeCode = entity.getModifyEmployeeCode();
            this.modifyDate = entity.getModifyDate() != null ? entity.getModifyDate().toString() : null;
        }

        public void applyStoreMaster(Dto0_StoreMaster store) {
            if (store != null) {
                this.branchName = store.getStoreName();
            }
        }
    }

    @Data
    public static class BusinessUnit {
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
}
