package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreJMDDORCh;
import lombok.Data;

/**
 * 지점연락망 DTO (insaorg:OrgCmpPgm_s)
 * 20 columns matching Fiddler response
 */
@Data
public class DtoBranchContactNetwork {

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

    public DtoBranchContactNetwork(StoreJMDDORCh entity) {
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

    public void applyStoreMaster(DtoStoreMaster store) {
        if (store != null) {
            this.branchName = store.getStoreName();
        }
    }
}
