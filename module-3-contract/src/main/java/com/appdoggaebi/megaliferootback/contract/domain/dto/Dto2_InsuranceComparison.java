package com.appdoggaebi.megaliferootback.contract.domain.dto;

import com.appdoggaebi.megaliferootback.common.domain.entity.InsuranceProductBGSNameHOSMR;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto2_InsuranceComparison {

    private String application;                // ← InsuranceProductBGSNameHOSMR.application (보험상품비교설명확인서_목록.신청년월)
    private Integer applicationSerialNumber;   // ← InsuranceProductBGSNameHOSMR.applicationSerialNumber (보험상품비교설명확인서_목록.신청년월일련번호)
    private String documentNumber;             // ← [계산] application + "-" + applicationSerialNumber
    private String requestDate;                // ← InsuranceProductBGSNameHOSMR.requestDate (보험상품비교설명확인서_목록.신청일자)
    private String employeeCode;               // ← InsuranceProductBGSNameHOSMR.EmployeeCode (보험상품비교설명확인서_목록.설계사원코드)
    private String policyNumber;               // ← InsuranceProductBGSNameHOSMR.policyNumber (보험상품비교설명확인서_목록.증권번호)
    private String contractDate;               // ← InsuranceProductBGSNameHOSMR.contractDate (보험상품비교설명확인서_목록.계약일자)
    private String contractor;                 // ← InsuranceProductBGSNameHOSMR.contractor (보험상품비교설명확인서_목록.계약자)
    private String birthDate;                  // ← InsuranceProductBGSNameHOSMR.birthDate (보험상품비교설명확인서_목록.생년월일)
    private String businessNumber;             // ← InsuranceProductBGSNameHOSMR.businessNumber (보험상품비교설명확인서_목록.사업자번호)
    private String insuranceCompanyCode;       // ← InsuranceProductBGSNameHOSMR.insuranceCompanyCode (보험상품비교설명확인서_목록.보험사코드)
    private String insuranceProduct;           // ← InsuranceProductBGSNameHOSMR.insuranceProduct (보험상품비교설명확인서_목록.보험상품)
    private String printYn;                    // ← InsuranceProductBGSNameHOSMR.Yn (보험상품비교설명확인서_목록.출력여부)
    private String printDate;                  // ← InsuranceProductBGSNameHOSMR.DateValue (보험상품비교설명확인서_목록.출력일자)
    private String confirmEmployeeCode;        // ← InsuranceProductBGSNameHOSMR.EmployeeCode2 (보험상품비교설명확인서_목록.확인사원코드)
    private String confirmDate;                // ← InsuranceProductBGSNameHOSMR.DateValue2 (보험상품비교설명확인서_목록.확인일자)
    private String registerEmployeeCode;       // ← InsuranceProductBGSNameHOSMR.registerEmployeeCode (보험상품비교설명확인서_목록.등록사원코드)
    private LocalDateTime registerDate;        // ← InsuranceProductBGSNameHOSMR.registerDate (보험상품비교설명확인서_목록.등록일자)

    // enrichment
    private String employeeName;               // ← [enrichment] Employee.employeeName lookup by employeeCode (사원마스터.사원명)
    private String insuranceCompanyName;       // ← [enrichment] 보험사명 캐시 lookup by insuranceCompanyCode
    private String registerEmployeeName;       // ← [enrichment] Employee.employeeName lookup by registerEmployeeCode (사원마스터.사원명)
    private String businessUnitName;           // ← [enrichment] 조직계층 사업단명
    private String headquartersName;           // ← [enrichment] 조직계층 본부명
    private String subBranchName;              // ← [enrichment] 조직계층 지점명
    private String centerName;                 // ← [enrichment] 조직계층 센터명
    private String teamName;                   // ← [enrichment] 조직계층 팀명

    public Dto2_InsuranceComparison(InsuranceProductBGSNameHOSMR entity) {
        this.application = entity.getApplication();
        this.applicationSerialNumber = entity.getApplicationSerialNumber();
        this.documentNumber = entity.getApplication() + "-" + entity.getApplicationSerialNumber();
        this.requestDate = entity.getRequestDate();
        this.employeeCode = entity.getEmployeeCode();
        this.policyNumber = entity.getPolicyNumber();
        this.contractDate = entity.getContractDate();
        this.contractor = entity.getContractor();
        this.birthDate = entity.getBirthDate();
        this.businessNumber = entity.getBusinessNumber();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.insuranceProduct = entity.getInsuranceProduct();
        this.printYn = entity.getYn();
        this.printDate = entity.getDateValue();
        this.confirmEmployeeCode = entity.getEmployeeCode2();
        this.confirmDate = entity.getDateValue2();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate();
    }
}
