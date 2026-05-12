package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCode;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCodeBSManagement;
import lombok.Data;

@Data
public class Dto0_InsuranceBranchCode {

    // 조직 계층 (StoreMaster JOIN)
    private String businessUnitCode;       // ← [enrichment] Dto0_StoreMaster.businessUnitCode (점포마스터.사업단) via applyStoreMaster()
    private String businessUnitName;       // ← [enrichment] 미설정 (서비스에서 별도 매핑 필요)
    private String headquartersCode;       // ← [enrichment] Dto0_StoreMaster.headquartersCode (점포마스터.본부) via applyStoreMaster()
    private String headquartersName;       // ← [enrichment] 미설정 (서비스에서 별도 매핑 필요)
    private String branchCode;             // ← [enrichment] Dto0_StoreMaster.storeCode (점포마스터.점포코드) via applyStoreMaster()
    private String branchName;             // ← [enrichment] 미설정 (서비스에서 별도 매핑 필요)

    // 보험사 정보
    private String insuranceCompanyName;   // ← [enrichment] 보험사코드→보험사명 매핑 (서비스에서 설정)

    // 엔티티 필드
    private String storeCode;              // ← StoreOSSRegistrationBranchCode.storeCode (점포_원수사등록지사코드.점포코드)
    private String insuranceCompanyCode;   // ← StoreOSSRegistrationBranchCode.insuranceCompanyCode (점포_원수사등록지사코드.보험사코드)
    private String registrationBranchCode; // ← StoreOSSRegistrationBranchCode.registrationBranchCode (점포_원수사등록지사코드.등록지사코드)
    private String delegationDate;         // ← StoreOSSRegistrationBranchCode.colUnnamed (점포_원수사등록지사코드.위임일)
    private String managementSubBranchName;     // ← StoreOSSRegistrationBranchCode.managementSubBranchName (점포_원수사등록지사코드.관리지점명)
    private String insuranceCompanySubBranchName; // ← StoreOSSRegistrationBranchCode.insuranceCompanySubBranchName (점포_원수사등록지사코드.보험사지점명)
    private String managementSubBranchManager;     // ← StoreOSSRegistrationBranchCode.managementSubBranchCode (점포_원수사등록지사코드.관리지점장)
    private String managementSubBranchManagerCode; // ← StoreOSSRegistrationBranchCode.managementSubBranchCodeCode (점포_원수사등록지사코드.관리지점장코드)
    private String personInCharge;         // ← StoreOSSRegistrationBranchCode.colUnnamed2 (점포_원수사등록지사코드.담당총무)
    private String mobile;                 // ← StoreOSSRegistrationBranchCode.mobile (점포_원수사등록지사코드.휴대폰)
    private String contactNumber;          // ← StoreOSSRegistrationBranchCode.colUnnamed3 (점포_원수사등록지사코드.연락처)
    private String fax;                    // ← StoreOSSRegistrationBranchCode.fax (점포_원수사등록지사코드.FAX)
    private String userId;                 // ← StoreOSSRegistrationBranchCode.colUnnamed4 (점포_원수사등록지사코드.아이디)
    private String password;               // ← StoreOSSRegistrationBranchCode.colUnnamed5 (점포_원수사등록지사코드.패스워드)
    private String certificationNumber;    // ← StoreOSSRegistrationBranchCode.PolicyNumber (점포_원수사등록지사코드.인증번호)
    private String designManager;          // ← StoreOSSRegistrationBranchCode.colUnnamed6 (점포_원수사등록지사코드.설계매니저)
    private String remarks;                // ← StoreOSSRegistrationBranchCode.remarks (점포_원수사등록지사코드.비고)
    private String previousOrganizationCode; // ← StoreOSSRegistrationBranchCode.previousOrganizationCode (점포_원수사등록지사코드.과거조직코드)
    private String previousStoreCode;      // ← StoreOSSRegistrationBranchCode.previousStoreCode (점포_원수사등록지사코드.과거점포코드)
    private String registerEmployeeCode;   // ← StoreOSSRegistrationBranchCode.registerEmployeeCode (점포_원수사등록지사코드.등록사원코드)
    private String registerDate;           // ← StoreOSSRegistrationBranchCode.registerDate (점포_원수사등록지사코드.등록일자)
    private String modifyEmployeeCode;     // ← StoreOSSRegistrationBranchCode.modifyEmployeeCode (점포_원수사등록지사코드.수정사원코드)
    private String modifyDate;             // ← StoreOSSRegistrationBranchCode.modifyDate (점포_원수사등록지사코드.수정일자)

    // StoreMaster 추가 필드
    private String associationBranchNumber; // ← [enrichment] Dto0_StoreMaster.associationBranchNumber (점포마스터.협회지점번호) via applyStoreMaster()
    private String useYn;                   // ← [enrichment] Dto0_StoreMaster.useYn (점포마스터.사용여부) via applyStoreMaster()
    private String useYnColor;              // ← [계산] useYn이 "T"가 아니면 "RED", 아니면 null

    public Dto0_InsuranceBranchCode(StoreOSSRegistrationBranchCode entity) {
        this.storeCode = entity.getStoreCode();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.registrationBranchCode = entity.getRegistrationBranchCode();
        this.delegationDate = entity.getColUnnamed();
        this.managementSubBranchName = entity.getManagementSubBranchName();
        this.insuranceCompanySubBranchName = entity.getInsuranceCompanySubBranchName();
        this.managementSubBranchManager = entity.getManagementSubBranchCode();
        this.managementSubBranchManagerCode = entity.getManagementSubBranchCodeCode();
        this.personInCharge = entity.getColUnnamed2();
        this.mobile = entity.getMobile();
        this.contactNumber = entity.getColUnnamed3();
        this.fax = entity.getFax();
        this.userId = entity.getColUnnamed4();
        this.password = entity.getColUnnamed5();
        this.certificationNumber = entity.getPolicyNumber();
        this.designManager = entity.getColUnnamed6();
        this.remarks = entity.getRemarks();
        this.previousOrganizationCode = entity.getPreviousOrganizationCode();
        this.previousStoreCode = entity.getPreviousStoreCode();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate() != null ? entity.getRegisterDate().toString() : null;
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.modifyDate = entity.getModifyDate() != null ? entity.getModifyDate().toString() : null;
    }

    public Dto0_InsuranceBranchCode(StoreOSSRegistrationBranchCodeBSManagement entity) {
        this.storeCode = entity.getStoreCode();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.registrationBranchCode = entity.getRegistrationBranchCode();
        this.delegationDate = entity.getColUnnamed();
        this.managementSubBranchName = entity.getManagementSubBranchName();
        this.insuranceCompanySubBranchName = entity.getInsuranceCompanySubBranchName();
        this.managementSubBranchManager = entity.getManagementSubBranchCode();
        this.managementSubBranchManagerCode = entity.getManagementSubBranchCodeCode();
        this.personInCharge = entity.getColUnnamed2();
        this.mobile = entity.getMobile();
        this.contactNumber = entity.getColUnnamed3();
        this.fax = entity.getFax();
        this.userId = entity.getColUnnamed4();
        this.password = entity.getColUnnamed5();
        this.certificationNumber = entity.getPolicyNumber();
        this.designManager = entity.getColUnnamed6();
        this.remarks = entity.getRemarks();
        this.previousOrganizationCode = entity.getPreviousOrganizationCode();
        this.previousStoreCode = entity.getPreviousStoreCode();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate() != null ? entity.getRegisterDate().toString() : null;
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.modifyDate = entity.getModifyDate() != null ? entity.getModifyDate().toString() : null;
    }

    public void applyStoreMaster(Dto0_StoreMaster store) {
        if (store != null) {
            this.businessUnitCode = store.getBusinessUnitCode();
            this.headquartersCode = store.getHeadquartersCode();
            this.branchCode = store.getStoreCode();
            this.associationBranchNumber = store.getAssociationBranchNumber();
            this.useYn = store.getUseYn();
            this.useYnColor = "T".equals(store.getUseYn()) ? null : "RED";
        }
    }
}
