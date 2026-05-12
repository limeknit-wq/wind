package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import lombok.Data;

@Data
public class Dto3_Employee {

    private String employeeCode;          // Employee.employeeCode
    private String residentNumber;        // Employee.residentNumber
    private String employeeName;          // Employee.employeeName
    private String employeeNameChinese;   // Employee.employeeNameChinese
    private String employeeNameEnglish;   // Employee.employeeNameEnglish
    private String actualBirthday;        // Employee.actualBirthday
    private String gender;                // Employee.gender
    private String photo;                 // Employee.photo
    private String previousCompany;       // Employee.previousCompany
    private String joinDate;              // Employee.joinDate
    private String commissionDate;        // Employee.commissionDate
    private String resignDate;            // Employee.resignDate
    private String dismissalDate;         // Employee.dismissalDate
    private String recommissionDate;      // Employee.recommissionDate
    private String redismissalDate;       // Employee.redismissalDate
    private String redismissalReason;     // Employee.redismissalReason
    private String employeeType;          // Employee.employeeType
    private String employmentType;        // Employee.employmentType
    private String employmentDetail;      // Employee.employmentDetail
    private String joinType;              // Employee.joinType
    private String lifeInsuranceCompany;       // Employee.lifeInsuranceCompany
    private String lifeInsuranceQualification; // Employee.lifeInsuranceQualification
    private String nonLifeInsuranceCompany;    // Employee.nonLifeInsuranceCompany
    private String nonLifeInsuranceQualification; // Employee.nonLifeInsuranceQualification
    private String thirdInsuranceQualification; // Employee.thirdInsuranceQualification
    private String variableQualification;      // Employee.variableQualification
    private String variableNumber;             // Employee.variableNumber
    private String variableDate;               // Employee.variableDate
    private String variableCertificateType;    // Employee.variableCertificateType
    private String socialInsuranceJoinDate;    // Employee.socialInsuranceJoinDate
    private String email;                      // Employee.email
    private String registeredAddress1;         // Employee.registeredAddress1
    private String registeredAddress2;         // Employee.registeredAddress2
    private String registeredZipCode;          // Employee.registeredZipCode
    private String currentAddress1;            // Employee.currentAddress1
    private String currentAddress2;            // Employee.currentAddress2
    private String currentZipCode;             // Employee.currentZipCode
    private String phoneNumber;                // Employee.phoneNumber
    private String mobile;                     // Employee.mobile
    private String mobile1;                    // Employee.mobile1
    private String mobile2;                    // Employee.mobile2
    private String mobile3;                    // Employee.mobile3
    private String directStore;             // Employee.directStore
    private String storeCode;               // Employee.storeCode
    private String rankCode;                // Employee.rankCode
    private String positionCode;            // Employee.positionCode
    private String dutyCode;                // Employee.dutyCode
    private String jobGroupCode;            // Employee.jobGroupCode
    private String accountNumber;           // Employee.accountNumber
    private String bank;                    // Employee.bank
    private String accountHolder;           // Employee.accountHolder
    private String resignedYn;              // Employee.resignedYn
    private String contractStartDate;       // Employee.contractStartDate
    private String contractEndDate;         // Employee.contractEndDate
    private String foreignerYn;             // Employee.foreignerYn
    private String nationality;             // Employee.nationality
    private String settlementTarget;        // Employee.settlementTarget
    private String installmentPaymentYn;    // Employee.installmentPaymentYn
    private String activeYn;                // Employee.activeYn
    private String associationRegistrationStatus; // Employee.associationRegistrationStatus
    private String associationUniqueNumber; // Employee.associationUniqueNumber
    private String affiliatedBranchAssociationCode; // Employee.affiliatedBranchAssociationCode
    private String trainingCompletedYn;     // Employee.trainingCompletedYn
    private String lifeInsuranceSuspensionTarget; // Employee.lifeInsuranceSuspensionTarget
    private String nonLifeInsuranceSuspensionTarget; // Employee.nonLifeInsuranceSuspensionTarget
    private String mlkEmployeeNumber;       // Employee.mlkEmployeeNumber
    private String seed;                    // Employee.seed
    private String specialCommissionYn;     // Employee.specialCommissionYn
    private String companyCode;              // Employee.companyCode
    private String channel;                  // Employee.channel
    private String headquartersCode;         // Employee.headquartersCode
    private String businessUnitCode;         // Employee.businessUnitCode
    private String branchCode;               // Employee.branchCode
    private String subBranchCode;            // Employee.subBranchCode
    private String teamCode;                 // Employee.teamCode
    private String storeCode01;              // Employee.storeCode01
    private String storeCode02;              // Employee.storeCode02
    private String storeCode03;              // Employee.storeCode03
    private String storeCode04;              // Employee.storeCode04
    private String lastOrganizationChangeDate; // Employee.lastOrganizationChangeDate
    private String introducerEmployeeCode;   // Employee.introducerEmployeeCode
    private String introducerCommissionPaymentYn; // Employee.introducerCommissionPaymentYn
    private String commissionTargetYn;       // Employee.commissionTargetYn
    private String teamLeaderGrade;          // Employee.teamLeaderGrade
    private String teamLeaderGradeApplyMonth; // Employee.teamLeaderGradeApplyMonth
    private String uniqueNumber;             // Employee.uniqueNumber
    private String logicalDeleteYn;          // Employee.logicalDeleteYn
    private String deleteReason;             // Employee.deleteReason
    private String previousOrganizationCode; // Employee.previousOrganizationCode
    private String previousStoreCode;        // Employee.previousStoreCode
    private String autoResignProcessDate;    // Employee.autoResignProcessDate
    private Integer employeeId;              // Employee.employeeId
    private Integer commissionGrade;         // Employee.commissionGrade
    private Integer autoGrade;               // Employee.autoGrade
    private Integer generalGrade;            // Employee.generalGrade
    private Integer accumulationGrade;       // Employee.accumulationGrade
    private Integer maintenanceGrade;        // Employee.maintenanceGrade
    private Integer nonLifeGrade;            // Employee.nonLifeGrade
    private Integer nonLifeMaintenanceGrade; // Employee.nonLifeMaintenanceGrade
    private String remarks;                  // Employee.remarks

    private String storeName;              // 소속점포명 | StoreMaster.storeName
    private String rankName;               // 직급명 | SY_HRCODE.NM_CODE (CL_CODE='IS10')
    private String birthDate;              // 생년월일 | 네이티브SQL (주민번호 앞6자리)
    private String businessUnitName;       // 사업단 | StoreMaster 트리탐색
    private String headquartersName;       // 본부명 | StoreMaster 트리탐색
    private String branchName;             // 지점명 | StoreMaster 트리탐색
    private String centerName;             // 센터(팀) | StoreMaster 직상점포명
    private String teamName;               // 팀명 | StoreMaster 트리탐색
    private String introducerEmployeeName; // 유치사원명 | Employee.employeeName (introducerEmployeeCode)

    // === SAZ 기반 추가 필드 ===
    private String officeWorkerYn;              // (SP가상컬럼)
    private String marriedYn;                   // (SP가상컬럼)
    private String disabilityGrade;             // (SP가상컬럼)
    private String disabledYn;                  // (SP가상컬럼)
    private String foreignerResidenceCode;      // (SP가상컬럼)
    private String socialInsuranceYn;           // (SP가상컬럼)
    private String specialWorkerIndustrial;     // (SP가상컬럼)
    private String nameChangeYn;                // (SP가상컬럼)
    private String previousName;                // (SP가상컬럼)
    private String incomeTypeEmployment;        // 네이티브SQL: 사원_상세1.소득구분_근로소득
    private String incomeTypeBusiness;          // 네이티브SQL: 사원_상세1.소득구분_사업소득
    private String incomeTypeOther;             // 네이티브SQL: 사원_상세1.소득구분_기타소득
    private String incomeTypeInput;             // 네이티브SQL: 사원_상세1.소득구분_입력항목
    private String businessSuspensionStartDate; // (SP가상컬럼)
    private String businessSuspensionEndDate;   // (SP가상컬럼)
    private String spinoff;                     // (SP가상컬럼)
    private String positionDelegationMonth;     // (SP가상컬럼)
    private String lifeAssociationCareerYn;     // 네이티브SQL: 사원_상세2.생보협회경력여부 또는 사원_상세1.생보유자격여부
    private String nonLifeAssociationCareerYn;  // 네이티브SQL: 사원_상세2.손보협회경력여부 또는 사원_상세1.손보유자격여부
    private String lifeAssociationRegistrationDate;    // 네이티브SQL: 사원_상세2.생보협회등록일자
    private String nonLifeAssociationRegistrationDate; // 네이티브SQL: 사원_상세2.손보협회등록일자
    private String lifeAssociationCancellationDate;    // 네이티브SQL: 사원_상세2.생보협회말소일자
    private String nonLifeAssociationCancellationDate; // 네이티브SQL: 사원_상세2.손보협회말소일자
    private String lifeQualificationCategory;   // 네이티브SQL: 사원_상세2.생보자격구분
    private String nonLifeQualificationCategory; // (SP가상컬럼)
    private String lifeAssociationInsurer;      // 네이티브SQL: 사원_상세2.생보협회보험사
    private String nonLifeAssociationInsurer;   // 네이티브SQL: 사원_상세2.손보협회보험사
    private String lifeTrainingCompletedYn;     // 네이티브SQL: 사원_상세2.생보교육이수여부
    private String lifeTrainingStartDate;       // 네이티브SQL: 사원_상세2.생보교육시작일자
    private String lifeTrainingEndDate;         // 네이티브SQL: 사원_상세2.생보교육종료일자
    private String nonLifeTrainingCompletedYn;  // 네이티브SQL: 사원_상세2.손보교육이수여부
    private String nonLifeTrainingStartDate;    // 네이티브SQL: 사원_상세2.손보교육시작일자
    private String nonLifeTrainingEndDate;      // 네이티브SQL: 사원_상세2.손보교육종료일자
    private String associationBranchNumber;     // (SP가상컬럼)
    private String associationDeclarationName;  // 네이티브SQL: 점포마스터.협회신고명 via 소속지점협회코드 JOIN
    private String businessStartDate;           // 네이티브SQL: 사원_상세1.영업게시일
    private String accountRemarks;              // (SP가상컬럼)
    private String appointmentDate;             // (SP가상컬럼)

    public Dto3_Employee(Employee entity) {
        this.employeeCode = entity.getEmployeeCode();
        this.residentNumber = entity.getResidentNumber();
        this.employeeName = entity.getEmployeeName();
        this.employeeNameChinese = entity.getEmployeeNameChinese();
        this.employeeNameEnglish = entity.getEmployeeNameEnglish();
        this.actualBirthday = entity.getActualBirthday();
        this.gender = entity.getGender();
        this.photo = entity.getPhoto();
        this.previousCompany = entity.getPreviousCompany();
        this.joinDate = entity.getJoinDate();
        this.commissionDate = entity.getCommissionDate();
        this.resignDate = entity.getResignDate();
        this.dismissalDate = entity.getDismissalDate();
        this.recommissionDate = entity.getRecommissionDate();
        this.redismissalDate = entity.getRedismissalDate();
        this.redismissalReason = entity.getRedismissalReason();
        this.employeeType = entity.getEmployeeType();
        this.employmentType = entity.getEmploymentType();
        this.employmentDetail = entity.getEmploymentDetail();
        this.joinType = entity.getJoinType();
        this.lifeInsuranceCompany = entity.getLifeInsuranceCompany();
        this.lifeInsuranceQualification = entity.getLifeInsuranceQualification();
        this.nonLifeInsuranceCompany = entity.getNonLifeInsuranceCompany();
        this.nonLifeInsuranceQualification = entity.getNonLifeInsuranceQualification();
        this.thirdInsuranceQualification = entity.getThirdInsuranceQualification();
        this.variableQualification = entity.getVariableQualification();
        this.variableNumber = entity.getVariableNumber();
        this.variableDate = entity.getVariableDate();
        this.variableCertificateType = entity.getVariableCertificateType();
        this.socialInsuranceJoinDate = entity.getSocialInsuranceJoinDate();
        this.email = entity.getEmail();
        this.registeredAddress1 = entity.getRegisteredAddress1();
        this.registeredAddress2 = entity.getRegisteredAddress2();
        this.registeredZipCode = entity.getRegisteredZipCode();
        this.currentAddress1 = entity.getCurrentAddress1();
        this.currentAddress2 = entity.getCurrentAddress2();
        this.currentZipCode = entity.getCurrentZipCode();
        this.phoneNumber = entity.getPhoneNumber();
        this.mobile = entity.getMobile();
        this.mobile1 = entity.getMobile1();
        this.mobile2 = entity.getMobile2();
        this.mobile3 = entity.getMobile3();
        this.directStore = entity.getDirectStore();
        this.storeCode = entity.getStoreCode();
        this.rankCode = entity.getRankCode();
        this.positionCode = entity.getPositionCode();
        this.dutyCode = entity.getDutyCode();
        this.jobGroupCode = entity.getJobGroupCode();
        this.accountNumber = entity.getAccountNumber();
        this.bank = entity.getBank();
        this.accountHolder = entity.getAccountHolder();
        this.resignedYn = entity.getResignedYn();
        this.contractStartDate = entity.getContractStartDate();
        this.contractEndDate = entity.getContractEndDate();
        this.foreignerYn = entity.getForeignerYn();
        this.nationality = entity.getNationality();
        this.settlementTarget = entity.getSettlementTarget();
        this.installmentPaymentYn = entity.getInstallmentPaymentYn();
        this.activeYn = entity.getActiveYn();
        this.associationRegistrationStatus = entity.getAssociationRegistrationStatus();
        this.associationUniqueNumber = entity.getAssociationUniqueNumber();
        this.affiliatedBranchAssociationCode = entity.getAffiliatedBranchAssociationCode();
        this.trainingCompletedYn = entity.getTrainingCompletedYn();
        this.lifeInsuranceSuspensionTarget = entity.getLifeInsuranceSuspensionTarget();
        this.nonLifeInsuranceSuspensionTarget = entity.getNonLifeInsuranceSuspensionTarget();
        this.mlkEmployeeNumber = entity.getMlkEmployeeNumber();
        this.seed = entity.getSeed();
        this.specialCommissionYn = entity.getSpecialCommissionYn();
        this.companyCode = entity.getCompanyCode();
        this.channel = entity.getChannel();
        this.headquartersCode = entity.getHeadquartersCode();
        this.businessUnitCode = entity.getBusinessUnitCode();
        this.branchCode = entity.getBranchCode();
        this.subBranchCode = entity.getSubBranchCode();
        this.teamCode = entity.getTeamCode();
        this.storeCode01 = entity.getStoreCode01();
        this.storeCode02 = entity.getStoreCode02();
        this.storeCode03 = entity.getStoreCode03();
        this.storeCode04 = entity.getStoreCode04();
        this.lastOrganizationChangeDate = entity.getLastOrganizationChangeDate();
        this.introducerEmployeeCode = entity.getIntroducerEmployeeCode();
        this.introducerCommissionPaymentYn = entity.getIntroducerCommissionPaymentYn();
        this.commissionTargetYn = entity.getCommissionTargetYn();
        this.teamLeaderGrade = entity.getTeamLeaderGrade();
        this.teamLeaderGradeApplyMonth = entity.getTeamLeaderGradeApplyMonth();
        this.uniqueNumber = entity.getUniqueNumber();
        this.logicalDeleteYn = entity.getLogicalDeleteYn();
        this.deleteReason = entity.getDeleteReason();
        this.previousOrganizationCode = entity.getPreviousOrganizationCode();
        this.previousStoreCode = entity.getPreviousStoreCode();
        this.autoResignProcessDate = entity.getAutoResignProcessDate();
        this.employeeId = entity.getEmployeeId();
        this.commissionGrade = entity.getCommissionGrade();
        this.autoGrade = entity.getAutoGrade();
        this.generalGrade = entity.getGeneralGrade();
        this.accumulationGrade = entity.getAccumulationGrade();
        this.maintenanceGrade = entity.getMaintenanceGrade();
        this.nonLifeGrade = entity.getNonLifeGrade();
        this.nonLifeMaintenanceGrade = entity.getNonLifeMaintenanceGrade();
        this.remarks = entity.getRemarks();

        // SP JOIN 가상컬럼 (Entity 매핑 없음)
    }
}
