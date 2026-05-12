package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import lombok.Data;

@Data
public class Dto3_Employee {

    private String employeeCode;          // Employee.employeeCode (사원마스터$$.사원코드)
    private String residentNumber;        // Employee.residentNumber (사원마스터$$.주민번호)
    private String employeeName;          // Employee.employeeName (사원마스터$$.사원명)
    private String employeeNameChinese;   // Employee.employeeNameChinese (사원마스터$$.사원명_한자)
    private String employeeNameEnglish;   // Employee.employeeNameEnglish (사원마스터$$.사원명_영문)
    private String actualBirthday;        // Employee.actualBirthday (사원마스터$$.실제생일)
    private String gender;                // Employee.gender (사원마스터$$.성별)
    private String photo;                 // Employee.photo (사원마스터$$.사진)
    private String previousCompany;       // Employee.previousCompany (사원마스터$$.출신회사)
    private String joinDate;              // Employee.joinDate (사원마스터$$.입사일자)
    private String commissionDate;        // Employee.commissionDate (사원마스터$$.위촉일자)
    private String resignDate;            // Employee.resignDate (사원마스터$$.퇴직일자)
    private String dismissalDate;         // Employee.dismissalDate (사원마스터$$.해촉일자)
    private String recommissionDate;      // Employee.recommissionDate (사원마스터$$.재위촉일자)
    private String redismissalDate;       // Employee.redismissalDate (사원마스터$$.재해촉일자)
    private String redismissalReason;     // Employee.redismissalReason (사원마스터$$.재해촉사유)
    private String employeeType;          // Employee.employeeType (사원마스터$$.사원구분)
    private String employmentType;        // Employee.employmentType (사원마스터$$.재직구분)
    private String employmentDetail;      // Employee.employmentDetail (사원마스터$$.재직상세)
    private String joinType;              // Employee.joinType (사원마스터$$.입사구분)
    private String lifeInsuranceCompany;       // Employee.lifeInsuranceCompany (사원마스터$$.생보사)
    private String lifeInsuranceQualification; // Employee.lifeInsuranceQualification (사원마스터$$.생보사자격)
    private String nonLifeInsuranceCompany;    // Employee.nonLifeInsuranceCompany (사원마스터$$.손보사)
    private String nonLifeInsuranceQualification; // Employee.nonLifeInsuranceQualification (사원마스터$$.손보사자격)
    private String thirdInsuranceQualification; // Employee.thirdInsuranceQualification (사원마스터$$.제3보자격)
    private String variableQualification;      // Employee.variableQualification (사원마스터$$.변액자격)
    private String variableNumber;             // Employee.variableNumber (사원마스터$$.변액번호)
    private String variableDate;               // Employee.variableDate (사원마스터$$.변액일자)
    private String variableCertificateType;    // Employee.variableCertificateType (사원마스터$$.변액자격증종류)
    private String socialInsuranceJoinDate;    // Employee.socialInsuranceJoinDate (사원마스터$$.사대보험가입일)
    private String email;                      // Employee.email (사원마스터$$.이메일)
    private String registeredAddress1;         // Employee.registeredAddress1 (사원마스터$$.주민등록지주소1)
    private String registeredAddress2;         // Employee.registeredAddress2 (사원마스터$$.주민등록지주소2)
    private String registeredZipCode;          // Employee.registeredZipCode (사원마스터$$.주민등록지우편번호)
    private String currentAddress1;            // Employee.currentAddress1 (사원마스터$$.현주소1)
    private String currentAddress2;            // Employee.currentAddress2 (사원마스터$$.현주소2)
    private String currentZipCode;             // Employee.currentZipCode (사원마스터$$.현주소우편번호)
    private String phoneNumber;                // Employee.phoneNumber (사원마스터$$.전화번호)
    private String mobile;                     // Employee.mobile (사원마스터$$.휴대폰)
    private String mobile1;                    // Employee.mobile1 (사원마스터$$.휴대폰1)
    private String mobile2;                    // Employee.mobile2 (사원마스터$$.휴대폰2)
    private String mobile3;                    // Employee.mobile3 (사원마스터$$.휴대폰3)
    private String directStore;             // Employee.directStore (사원마스터$$.직상점포)
    private String storeCode;               // Employee.storeCode (사원마스터$$.점포코드)
    private String rankCode;                // Employee.rankCode (사원마스터$$.직위코드)
    private String positionCode;            // Employee.positionCode (사원마스터$$.직책코드)
    private String dutyCode;                // Employee.dutyCode (사원마스터$$.직무코드)
    private String jobGroupCode;            // Employee.jobGroupCode (사원마스터$$.직군코드)
    private String accountNumber;           // Employee.accountNumber (사원마스터$$.계좌번호)
    private String bank;                    // Employee.bank (사원마스터$$.은행)
    private String accountHolder;           // Employee.accountHolder (사원마스터$$.예금주)
    private String resignedYn;              // Employee.resignedYn (사원마스터$$.퇴직여부)
    private String contractStartDate;       // Employee.contractStartDate (사원마스터$$.계약시작일자)
    private String contractEndDate;         // Employee.contractEndDate (사원마스터$$.계약종료일자)
    private String foreignerYn;             // Employee.foreignerYn (사원마스터$$.외국인여부)
    private String nationality;             // Employee.nationality (사원마스터$$.국적)
    private String settlementTarget;        // Employee.settlementTarget (사원마스터$$.정산대상)
    private String installmentPaymentYn;    // Employee.installmentPaymentYn (사원마스터$$.분급대상여부)
    private String activeYn;                // Employee.activeYn (사원마스터$$.활동여부)
    private String associationRegistrationStatus; // Employee.associationRegistrationStatus (사원마스터$$.협회등록상태)
    private String associationUniqueNumber; // Employee.associationUniqueNumber (사원마스터$$.협회고유번호)
    private String affiliatedBranchAssociationCode; // Employee.affiliatedBranchAssociationCode (사원마스터$$.소속지점협회코드)
    private String trainingCompletedYn;     // Employee.trainingCompletedYn (사원마스터$$.교육이수여부)
    private String lifeInsuranceSuspensionTarget; // Employee.lifeInsuranceSuspensionTarget (사원마스터$$.생보모집정지대상)
    private String nonLifeInsuranceSuspensionTarget; // Employee.nonLifeInsuranceSuspensionTarget (사원마스터$$.손보모집정지대상)
    private String mlkEmployeeNumber;       // Employee.mlkEmployeeNumber (사원마스터$$.MLK사번)
    private String seed;                    // Employee.seed (사원마스터$$.시드)
    private String specialCommissionYn;     // Employee.specialCommissionYn (사원마스터$$.특별위촉여부)
    private String companyCode;              // Employee.companyCode (사원마스터$$.회사코드)
    private String channel;                  // Employee.channel (사원마스터$$.채널)
    private String headquartersCode;         // Employee.headquartersCode (사원마스터$$.본부)
    private String businessUnitCode;         // Employee.businessUnitCode (사원마스터$$.사업단)
    private String branchCode;               // Employee.branchCode (사원마스터$$.지사)
    private String subBranchCode;            // Employee.subBranchCode (사원마스터$$.지점)
    private String teamCode;                 // Employee.teamCode (사원마스터$$.팀)
    private String storeCode01;              // Employee.storeCode01 (사원마스터$$.점포코드01)
    private String storeCode02;              // Employee.storeCode02 (사원마스터$$.점포코드02)
    private String storeCode03;              // Employee.storeCode03 (사원마스터$$.점포코드03)
    private String storeCode04;              // Employee.storeCode04 (사원마스터$$.점포코드04)
    private String lastOrganizationChangeDate; // Employee.lastOrganizationChangeDate (사원마스터$$.최종조직변경일)
    private String introducerEmployeeCode;   // Employee.introducerEmployeeCode (사원마스터$$.도입자사원코드)
    private String introducerCommissionPaymentYn; // Employee.introducerCommissionPaymentYn (사원마스터$$.도입자수수료지급여부)
    private String commissionTargetYn;       // Employee.commissionTargetYn (사원마스터$$.수수료대상여부)
    private String teamLeaderGrade;          // Employee.teamLeaderGrade (사원마스터$$.팀장등급)
    private String teamLeaderGradeApplyMonth; // Employee.teamLeaderGradeApplyMonth (사원마스터$$.팀장등급적용년월)
    private String uniqueNumber;             // Employee.uniqueNumber (사원마스터$$.고유번호)
    private String logicalDeleteYn;          // Employee.logicalDeleteYn (사원마스터$$.논리삭제여부)
    private String deleteReason;             // Employee.deleteReason (사원마스터$$.삭제사유)
    private String previousOrganizationCode; // Employee.previousOrganizationCode (사원마스터$$.과거조직코드)
    private String previousStoreCode;        // Employee.previousStoreCode (사원마스터$$.과거점포코드)
    private String autoResignProcessDate;    // Employee.autoResignProcessDate (사원마스터$$.자동퇴사처리일)
    private Integer employeeId;              // Employee.employeeId (사원마스터$$.사원아이디)
    private Integer commissionGrade;         // Employee.commissionGrade (사원마스터$$.수수료등급)
    private Integer autoGrade;               // Employee.autoGrade (사원마스터$$.자동차등급)
    private Integer generalGrade;            // Employee.generalGrade (사원마스터$$.일반등급)
    private Integer accumulationGrade;       // Employee.accumulationGrade (사원마스터$$.적립등급)
    private Integer maintenanceGrade;        // Employee.maintenanceGrade (사원마스터$$.유지등급)
    private Integer nonLifeGrade;            // Employee.nonLifeGrade (사원마스터$$.손보등급)
    private Integer nonLifeMaintenanceGrade; // Employee.nonLifeMaintenanceGrade (사원마스터$$.손보유지등급)
    private String remarks;                  // Employee.remarks (사원마스터$$.비고)

    /** 조인으로 채워지는 점포명 */
    private String storeName;              // StoreMaster.storeName (점포마스터.점포명) via Employee.storeCode

    /** SY_HRCODE JOIN: 직급명 (IS10 기준, 예: 대표이사, FC) */
    private String rankName;               // SY_HRCODE.NM_CODE (CL_CODE='IS10') via Employee.positionCode

    // === 사원현황 그리드용 추가 필드 ===
    /** 생년월일 (주민번호 앞 6자리 또는 실제생일) */
    private String birthDate;              // 네이티브SQL: 실제생일 또는 주민번호 앞6자리
    /** 조직 계층명 */
    private String businessUnitName;       // 점포마스터 트리탐색 (점포레벨=1)
    private String headquartersName;       // 점포마스터 트리탐색 (점포레벨=2)
    private String branchName;             // 점포마스터 트리탐색 (점포레벨=3,4)
    private String centerName;             // 점포마스터 트리탐색 - 직상점포명
    private String teamName;               // 점포마스터 트리탐색 (점포레벨=5)
    /** 유치사원명 (도입자사원코드 JOIN) */
    private String introducerEmployeeName; // 네이티브SQL: Employee.employeeName via introducerEmployeeCode JOIN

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
