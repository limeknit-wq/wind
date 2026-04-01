package com.appdoggaebi.megaliferootback.common.domain.dto;

import com.appdoggaebi.megaliferootback.common.domain.entity.ProductCode;
import lombok.Data;

@Data
public class DtoProductCode {
    private Integer serialNumber;
    private String partnerCompanyCode;
    private String productCode;
    private String partnerProductCode;
    private String productType;
    private String productName;
    private String representativeProductName;
    private String insuranceTypeCode;
    private String productMajorCategory;
    private String productMiddleCategory;
    private String productMinorCategory;
    private String commissionCategory;
    private Integer productAmount;
    private Integer installment;
    private String saleStartDate;
    private String saleEndDate;
    private String remarks;

    public DtoProductCode(ProductCode entity) {
        this.serialNumber = entity.getSerialNumber();
        this.partnerCompanyCode = entity.getPartnerCompanyCode();
        this.productCode = entity.getProductCode();
        this.partnerProductCode = entity.getPartnerProductCode();
        this.productType = entity.getProductType();
        this.productName = entity.getProductName();
        this.representativeProductName = entity.getRepresentativeProductName();
        this.insuranceTypeCode = entity.getInsuranceTypeCode();
        this.productMajorCategory = entity.getProductMajorCategory();
        this.productMiddleCategory = entity.getProductMiddleCategory();
        this.productMinorCategory = entity.getProductMinorCategory();
        this.commissionCategory = entity.getCommissionCategory();
        this.productAmount = entity.getProductAmount();
        this.installment = entity.getInstallment();
        this.saleStartDate = entity.getSaleStartDate();
        this.saleEndDate = entity.getSaleEndDate();
        this.remarks = entity.getRemarks();
    }
}
