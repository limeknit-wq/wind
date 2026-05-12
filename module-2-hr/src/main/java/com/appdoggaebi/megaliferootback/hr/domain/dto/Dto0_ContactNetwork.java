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
        private String businessUnitName;  // 조직트리 탐색으로 설정 (점포마스터 계층)
        private String headquartersName;  // 조직트리 탐색으로 설정 (점포마스터 계층)
        private String branchName;        // Dto0_StoreMaster.storeName (점포마스터.점포명) via applyStoreMaster()
        private String centerTeam;        // (미사용)
        private String name;              // StoreJMDDORCh.Name (점포_직무담당연락처.성명)
        private String mobile;            // StoreJMDDORCh.mobile (점포_직무담당연락처.휴대폰)
        private String phoneNumber;       // StoreJMDDORCh.phoneNumber (점포_직무담당연락처.전화번호)
        private String email;             // StoreJMDDORCh.email (점포_직무담당연락처.이메일)
        private String fax;               // StoreJMDDORCh.colUnnamed2 (점포_직무담당연락처.팩스)
        private Integer serialNumber;     // StoreJMDDORCh.serialNumber (점포_직무담당연락처.일련번호)
        private String storeCode;         // StoreJMDDORCh.storeCode (점포_직무담당연락처.점포코드)
        private String positionDuty;      // StoreJMDDORCh.colUnnamed (점포_직무담당연락처.직책담당업무)
        private String remarks;           // StoreJMDDORCh.remarks (점포_직무담당연락처.비고)
        private String zipCode;           // StoreJMDDORCh.zipCode (점포_직무담당연락처.우편번호)
        private String address;           // StoreJMDDORCh.colUnnamed3 (점포_직무담당연락처.주소)
        private String detailAddress;     // StoreJMDDORCh.detail (점포_직무담당연락처.상세주소)
        private String registerEmployeeCode;  // StoreJMDDORCh.registerEmployeeCode (점포_직무담당연락처.등록사원코드)
        private String registerDate;      // StoreJMDDORCh.registerDate (점포_직무담당연락처.등록일자)
        private String modifyEmployeeCode;    // StoreJMDDORCh.modifyEmployeeCode (점포_직무담당연락처.수정사원코드)
        private String modifyDate;        // StoreJMDDORCh.modifyDate (점포_직무담당연락처.수정일자)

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
        private String businessUnitName;  // (미구현)
        private String headquartersName;  // (미구현)
        private String branchName;        // (미구현)
        private String centerTeam;        // (미구현)
        private String name;              // (미구현)
        private String employmentStatus;  // (미구현)
        private String mobile;            // (미구현)
        private String phoneNumber;       // (미구현)
        private String email;             // (미구현)
        private String fax;               // (미구현)
        private String directStoreCode;   // (미구현)
        private Integer serialNumber;     // (미구현)
        private String employeeCode;      // (미구현)
        private String accounting;        // (미구현)
        private String hr;                // (미구현)
        private String commission;        // (미구현)
        private String contract;          // (미구현)
        private String complaint;         // (미구현)
        private String compliance;        // (미구현)
        private String guarantee;         // (미구현)
        private String remarks;           // (미구현)
        private String registerEmployeeCode;  // (미구현)
        private String registerDate;      // (미구현)
        private String modifyEmployeeCode;    // (미구현)
        private String modifyDate;        // (미구현)
    }
}
