package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractDOTUploadStatus2;
import lombok.Data;

@Data
public class Dto0_ContractDOTUploadStatus2 {

    private String insuranceCompanyCode;          // ← ContractDOTUploadStatus2.insuranceCompanyCode (계약데이터업로드현황.보험사코드)
    private String insuranceCompanyName;          // ← [enrichment] 보험사명 캐시 lookup by insuranceCompanyCode
    private String DateValue;                     // ← ContractDOTUploadStatus2.DateValue (계약데이터업로드현황.수금반영일자)
    private String retentionStandard;             // ← ContractDOTUploadStatus2.retentionStandard (계약데이터업로드현황.보유반영기준월)
    private String retentionUploadDateValue;      // ← ContractDOTUploadStatus2.retentionUploadDateValue (계약데이터업로드현황.보유업로드일자)
    private String remarks;                       // ← ContractDOTUploadStatus2.remarks (계약데이터업로드현황.비고)
    private String modifier;                      // ← ContractDOTUploadStatus2.modifier (계약데이터업로드현황.수정자)
    private String modifyDate;                    // ← ContractDOTUploadStatus2.modifyDate (계약데이터업로드현황.수정일자) → toLocalDate().toString()
    private String registrar;                     // ← ContractDOTUploadStatus2.registrar (계약데이터업로드현황.등록자)
    private String registerDate;                  // ← ContractDOTUploadStatus2.registerDate (계약데이터업로드현황.등록일자) → toLocalDate().toString()

    public Dto0_ContractDOTUploadStatus2(ContractDOTUploadStatus2 entity) {
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.DateValue = entity.getDateValue();
        this.retentionStandard = entity.getRetentionStandard();
        this.retentionUploadDateValue = entity.getRetentionUploadDateValue();
        this.remarks = entity.getRemarks();
        this.modifier = entity.getModifier();
        this.modifyDate = entity.getModifyDate() != null ? entity.getModifyDate().toLocalDate().toString() : null;
        this.registrar = entity.getRegistrar();
        this.registerDate = entity.getRegisterDate() != null ? entity.getRegisterDate().toLocalDate().toString() : null;
    }
}
