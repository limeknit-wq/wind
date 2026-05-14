package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationJOGSSPO;
import lombok.Data;

@Data
public class Dto1_DeclarationJOGSSPO {

    private Long serialNumber;
    private String confirmedMonth;      // ← HJDeclarationJOGSSPO.colUnnamed (확정년월)
    private String storeCode;           // ← HJDeclarationJOGSSPO.storeCode (점포코드)
    private String fileName;            // ← HJDeclarationJOGSSPO.fileName (파일명)
    private String filePath;            // ← HJDeclarationJOGSSPO.filePath (파일경로)
    private String remarks;             // ← HJDeclarationJOGSSPO.remarks (비고)

    // enrichment
    private String businessUnitName;    // ← StoreMaster.storeName (사업단명)
    private String fileAttachment;      // ← fileName (파일첨부 표시용)

    public Dto1_DeclarationJOGSSPO(HJDeclarationJOGSSPO entity) {
        this.serialNumber = entity.getSerialNumber();
        this.confirmedMonth = entity.getColUnnamed();
        this.storeCode = entity.getStoreCode();
        this.fileName = entity.getFileName();
        this.filePath = entity.getFilePath();
        this.remarks = entity.getRemarks();
        this.fileAttachment = entity.getFileName();
    }
}
