package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskInsuranceCompanyComplaint;
import lombok.Data;

@Data
public class Dto2_InsuranceCompanyComplaint {

    private String EmployeeCode;
    private Long serialNumber;
    private String receptionDate;
    private String HeadquartersCode;
    private String SubBranchCode;
    private String TeamCode;
    private String EmployeeName;
    private String processingCategory;
    private String complaintCategory;
    private String complaintType_Classification;
    private String complaintType_Classification2;
    private String complaintContent;
    private Long refundAmount;
    private String insuranceCompanyCode;
    private String policyNumber;
    private String complaintName;
    private String insurance_Contract;
    private String productName;
    private Long Premium_TotalPremium;
    private String colUnnamed;
    private Long lastPaymentInstallment;
    private String contractStatus;
    private String HeadquartersCode2;
    private String SubBranchCode2;
    private String TeamCode2;
    private String EmployeeCode2;
    private String EmployeeName2;
    private String complaintProcessing;
    private String complaintProcessing_ProcessDate;
    private String complaintProcessing_InsuranceCompany;
    private String complaintProcessing_InsuranceCompanyProcessDate;
    private String colUnnamed2;
    private String Yn;
    private String etc;
    private String FileName;
    private String colUnnamed3;

    public Dto2_InsuranceCompanyComplaint(RiskInsuranceCompanyComplaint entity) {
        this.EmployeeCode = entity.getEmployeeCode();
        this.serialNumber = entity.getSerialNumber();
        this.receptionDate = entity.getReceptionDate();
        this.HeadquartersCode = entity.getHeadquartersCode();
        this.SubBranchCode = entity.getSubBranchCode();
        this.TeamCode = entity.getTeamCode();
        this.EmployeeName = entity.getEmployeeName();
        this.processingCategory = entity.getProcessingCategory();
        this.complaintCategory = entity.getComplaintCategory();
        this.complaintType_Classification = entity.getComplaintType_Classification();
        this.complaintType_Classification2 = entity.getComplaintType_Classification2();
        this.complaintContent = entity.getComplaintContent();
        this.refundAmount = entity.getRefundAmount();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.complaintName = entity.getComplaintName();
        this.insurance_Contract = entity.getInsurance_Contract();
        this.productName = entity.getProductName();
        this.Premium_TotalPremium = entity.getPremium_TotalPremium();
        this.colUnnamed = entity.getColUnnamed();
        this.lastPaymentInstallment = entity.getLastPaymentInstallment();
        this.contractStatus = entity.getContractStatus();
        this.HeadquartersCode2 = entity.getHeadquartersCode2();
        this.SubBranchCode2 = entity.getSubBranchCode2();
        this.TeamCode2 = entity.getTeamCode2();
        this.EmployeeCode2 = entity.getEmployeeCode2();
        this.EmployeeName2 = entity.getEmployeeName2();
        this.complaintProcessing = entity.getComplaintProcessing();
        this.complaintProcessing_ProcessDate = entity.getComplaintProcessing_ProcessDate();
        this.complaintProcessing_InsuranceCompany = entity.getComplaintProcessing_InsuranceCompany();
        this.complaintProcessing_InsuranceCompanyProcessDate = entity.getComplaintProcessing_InsuranceCompanyProcessDate();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.Yn = entity.getYn();
        this.etc = entity.getEtc();
        this.FileName = entity.getFileName();
        this.colUnnamed3 = entity.getColUnnamed3();
    }
}
