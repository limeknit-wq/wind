# HR(module-2-hr) 컨트롤러 갭 리포트

- xadl Insaorg transaction: **67** unique params, 총 **353** 회 호출
- 백엔드 HR 컨트롤러 @RequestParam: **38** unique params
- 매칭 성공: **23** | 구현 갭: **23** | 미번역: **21**
- 백엔드 전용 (xadl에서 안 보냄): **24**

## 1) 구현 갭 — HR 컨트롤러에 추가 후보 (★)

| xadl | 영문 (제안) | 사용 | 대표 화면 |
|---|---|---:|---|
| `MOD` | `mode` | 36 | Insaorg\BranchAddressQ.xfdl |
| `TABINDEX` | `tabIndex` | 8 | Insaorg\FPSuretyInsurance.xfdl |
| `CD_DEPT` | `cdDept` | 8 | Insaorg\OrgCmpPgm.xfdl |
| `NO_REGIST` | `registrationNumber` | 4 | Insaorg\BranchClassEvaluation.xfdl |
| `최종조직변경일` | `lastOrgChangeDate` | 4 | Insaorg\OrgMove.xfdl |
| `신청상태구분` | `applicationStatusType` | 3 | Insaorg\AffiliateCompanyFire.xfdl |
| `신청상태` | `applicationStatus` | 3 | Insaorg\AffiliateCompanyFire.xfdl |
| `점포레벨` | `storeLevel` | 3 | Insaorg\BranchEffectiveGuarantee.xfdl |
| `업적년월` | `performanceMonth` | 3 | Insaorg\BranchGradeManage.xfdl |
| `대표코드` | `representativeCode` | 3 | Insaorg\OrgRequestPgm.xfdl |
| `등록자사원코드` | `registrantEmployeeCode` | 2 | Insaorg\BranchGradeManage.xfdl |
| `업무구분` | `businessType` | 2 | Insaorg\DocumentMaster.xfdl |
| `작업구분` | `operationType` | 2 | Insaorg\InsureComputerSystemReq.xfdl |
| `점포등급` | `storeGrade` | 2 | Insaorg\OrgRecuritRul.xfdl |
| `점포구분` | `storeCategory` | 2 | Insaorg\OrgRulMag.xfdl |
| `등급` | `grade` | 2 | Insaorg\OrgRulMag.xfdl |
| `증명서코드` | `certificateCode` | 1 | Insaorg\CertificateIssuePgm_NEW.xfdl |
| `문서번호` | `documentNumber` | 1 | Insaorg\CertificateIssuePgm_NEW.xfdl |
| `주민번호` | `residentNumber` | 1 | Insaorg\CertificateIssuePgm_NEW.xfdl |
| `DB명` | `database` | 1 | Insaorg\ExamBoardRequestPgm.xfdl |
| `시험일련번호` | `examSerialNumber` | 1 | Insaorg\ExamBoardRequestPgm.xfdl |
| `직상점포코드` | `directStoreCode` | 1 | Insaorg\PersonnelChange.xfdl |
| `해촉일련번호` | `dismissalSerialNumber` | 1 | Insaorg\ResignationApplicationPgm.xfdl |

## 2) 매칭 성공 (정상)

| xadl | 백엔드 | xadl 사용 | 백엔드 사용 |
|---|---|---:|---:|
| `점포코드` | `storeCode` | 53 | 37 |
| `사원코드` | `employeeCode` | 52 | 4 |
| `GBN` | `category` | 25 | 1 |
| `구분` | `category` | 22 | 1 |
| `등록사원코드` | `employeeCode` | 15 | 4 |
| `신청일련번호` | `applicationSerialNumber` | 8 | 1 |
| `보험사코드` | `insuranceCompanyCode` | 6 | 5 |
| `NO_EMP` | `employeeCode` | 6 | 4 |
| `saCode` | `employeeCode` | 6 | 4 |
| `기준년월` | `baseMonth` | 4 | 1 |
| `sGbn` | `category` | 4 | 1 |
| `조회년월` | `baseMonth` | 2 | 1 |
| `신청조회시작일` | `startDate` | 2 | 19 |
| `신청조회종료일` | `endDate` | 2 | 19 |
| `empCode` | `employeeCode` | 2 | 4 |
| `시작년월` | `startMonth` | 1 | 1 |
| `종료년월` | `endMonth` | 1 | 1 |
| `일련번호` | `serialNumber` | 1 | 1 |
| `등록시작일` | `startDate` | 1 | 19 |
| `등록종료일` | `endDate` | 1 | 19 |
| `재직구분` | `employmentType` | 1 | 1 |
| `bonbuCode` | `headquartersCode` | 1 | 3 |
| `사업단코드` | `businessUnitCode` | 1 | 2 |

## 3) 미번역 (translation_table.csv 추가 필요)

| xadl | 사용 | 대표 화면 |
|---|---:|---|
| `연차기준년` | 6 | Insaorg\SawonDeskDutyListF.xfdl |
| `gbnCode` | 6 | Insaorg\SawonDeskDutyListF.xfdl |
| `구분2` | 5 | Insaorg\CertificateIssuePgm_NEW.xfdl |
| `in_var2` | 4 | Insaorg\ExtUpSayoungF.xfdl |
| `저장구분` | 3 | Insaorg\PersonnelChange.xfdl |
| `지사` | 2 | Insaorg\OrgMove_Jisa_confirm.xfdl |
| `isCode` | 2 | Insaorg\SawonCertF.xfdl |
| `승인상태i` | 1 | Insaorg\AuthorityRequestPgm.xfdl |
| `직할여부` | 1 | Insaorg\BranchGradeManage.xfdl |
| `사용여부` | 1 | Insaorg\BranchGradeManage.xfdl |
| `변경접수상태` | 1 | Insaorg\ExamBoardRequestPgm.xfdl |
| `구분값` | 1 | Insaorg\FPSuretyInsuranceList.xfdl |
| `멘토사번` | 1 | Insaorg\JoinWorkSearch.xfdl |
| `본사` | 1 | Insaorg\OrgMove_confirm.xfdl |
| `경과차년도코드` | 1 | Insaorg\OrgRecuritRul.xfdl |
| `colName` | 1 | Insaorg\OrgRequestPgm.xfdl |
| `val` | 1 | Insaorg\OrgRequestPgm.xfdl |
| `jisaCode` | 1 | Insaorg\OrgRequestPgm.xfdl |
| `jijumCode` | 1 | Insaorg\OrgRequestPgm.xfdl |
| `연차기준년도` | 1 | Insaorg\SawonDeskDutyListF.xfdl |
| `빈값` | 1 | Insaorg\SY_BranchRelationMapping.xfdl |

## 4) 백엔드 전용 (xadl에서 안 보냄)

> 주의: 화면 외부에서 호출되거나, 페이징(`page`/`size`) 같은 인프라성 파라미터, 또는 미번역 누락일 수 있음.

| 백엔드 | 사용 |
|---|---:|
| `size` | 12 |
| `page` | 12 |
| `branchCode` | 3 |
| `status` | 3 |
| `applicationCategory` | 2 |
| `processingStatus` | 2 |
| `registrationCategory` | 2 |
| `renewalTarget` | 2 |
| `closedYn` | 2 |
| `dateFrom` | 1 |
| `resignedYn` | 1 |
| `dateTo` | 1 |
| `progressStatus` | 1 |
| `certificateType` | 1 |
| `categoryDetail` | 1 |
| `storeName` | 1 |
| `storeClassification` | 1 |
| `companyCode` | 1 |
| `useYn` | 1 |
| `channel` | 1 |
| `applicationYear` | 1 |
| `applicationMonth` | 1 |
| `applicationInstallment` | 1 |
| `associationRegisteredYn` | 1 |

## 5) 화면별 파라미터 매트릭스 (Insaorg)

| 화면 | xadl args (translated) |
|---|---|
| Insaorg\AffiliateCompanyFire.xfdl | `insuranceCompanyCode`, `employeeCode`, `applicationStatus`★, `applicationStatusType`★, `storeCode` |
| Insaorg\AuthorityRequestPgm.xfdl | `category`, `승인상태i`(?) |
| Insaorg\BranchAddressQ.xfdl | `mode`★ |
| Insaorg\BranchClassEvaluation.xfdl | `mode`★, `registrationNumber`★ |
| Insaorg\BranchCodeApplication.xfdl | `mode`★ |
| Insaorg\BranchEffectiveGuarantee.xfdl | `storeLevel`★ |
| Insaorg\BranchGradeManage.xfdl | `category`, `registrantEmployeeCode`★, `사용여부`(?), `performanceMonth`★, `storeCode`, `직할여부`(?) |
| Insaorg\BranchGuaranteeOverShortsVer3.xfdl | `employeeCode`, `performanceMonth`★, `storeCode` |
| Insaorg\BuildingRentView.xfdl | `insuranceCompanyCode`, `storeCode` |
| Insaorg\CertificateIssuePgm_NEW.xfdl | `category`, `구분2`(?), `documentNumber`★, `employeeCode`, `startMonth`, `endMonth`, `residentNumber`★, `certificateCode`★ |
| Insaorg\DivisionGuaranteeOverShortsVer3.xfdl | `employeeCode` |
| Insaorg\DocumentMaster.xfdl | `businessType`★, `performanceMonth`★ |
| Insaorg\EduBoardRequest.xfdl | `registrationNumber`★ |
| Insaorg\ExamBoardRequestPgm.xfdl | `database`★, `employeeCode`, `변경접수상태`(?), `examSerialNumber`★, `storeCode` |
| Insaorg\ExtUpSayoungF.xfdl | `in_var2`(?) |
| Insaorg\FPBosuEducationRenewal.xfdl | `category` |
| Insaorg\FPSuretyInsurance.xfdl | `tabIndex`★ |
| Insaorg\FPSuretyInsuranceList.xfdl | `구분값`(?), `startDate`, `endDate`, `employmentType`, `storeCode`, `baseMonth` |
| Insaorg\FPSuretyInsuranceSeoul.xfdl | `tabIndex`★ |
| Insaorg\FpNewMember.xfdl | `category`, `applicationSerialNumber`, `storeCode` |
| Insaorg\FpNewMember_executives.xfdl | `category`, `applicationSerialNumber`, `storeCode` |
| Insaorg\FpNewSawon.xfdl | `category`, `applicationSerialNumber`, `serialNumber`, `storeCode` |
| Insaorg\InsureCommunicationNetwork.xfdl | `mode`★ |
| Insaorg\InsureComputerSystemReq.xfdl | `mode`★, `operationType`★ |
| Insaorg\InsurePerformanceBond.xfdl | `tabIndex`★ |
| Insaorg\JoinWorkSearch.xfdl | `멘토사번`(?), `storeCode`, `baseMonth` |
| Insaorg\ManagementPromotionTargets.xfdl | `category`, `구분2`(?) |
| Insaorg\NewFPCodeUpload.xfdl | `category` |
| Insaorg\OrgCmpList.xfdl | `mode`★ |
| Insaorg\OrgCmpPgm.xfdl | `cdDept`★, `category`, `mode`★, `employeeCode`, `category`, `storeCode` |
| Insaorg\OrgCmpPgmDept.xfdl | `cdDept`★, `category`, `mode`★, `employeeCode`, `category`, `storeCode` |
| Insaorg\OrgCmpPgmJisa.xfdl | `category`, `mode`★, `employeeCode`, `category`, `storeCode` |
| Insaorg\OrgCmpPgm_CheckDept.xfdl | `mode`★, `employeeCode`, `storeCode` |
| Insaorg\OrgInsureJijum_bonsa.xfdl | `mode`★ |
| Insaorg\OrgMove.xfdl | `category`, `lastOrgChangeDate`★ |
| Insaorg\OrgMove_Jisa_confirm.xfdl | `category`, `applicationSerialNumber`, `startDate`, `endDate`, `storeCode`, `지사`(?) |
| Insaorg\OrgMove_confirm.xfdl | `category`, `본사`(?), `applicationSerialNumber`, `startDate`, `endDate`, `storeCode`, `지사`(?), `lastOrgChangeDate`★ |
| Insaorg\OrgRecuritRul.xfdl | `category`, `경과차년도코드`(?), `baseMonth`, `storeGrade`★ |
| Insaorg\OrgRequestPgm.xfdl | `headquartersCode`, `colName`(?), `jijumCode`(?), `jisaCode`(?), `val`(?), `representativeCode`★ |
| Insaorg\OrgRulMag.xfdl | `category`, `baseMonth`, `grade`★, `storeCategory`★ |
| Insaorg\PersonnelChange.xfdl | `category`, `구분2`(?), `저장구분`(?), `directStoreCode`★ |
| Insaorg\QualifiedFpReg.xfdl | `category`, `구분2`(?) |
| Insaorg\ResignationApplicationPgm.xfdl | `category`, `dismissalSerialNumber`★ |
| Insaorg\SY_BranchRelationMapping.xfdl | `registrantEmployeeCode`★, `빈값`(?), `storeLevel`★ |
| Insaorg\SawonAppointedRequest.xfdl | `employeeCode`, `representativeCode`★, `employeeCode`, `insuranceCompanyCode`, `employeeCode`, `storeCode` |
| Insaorg\SawonAppointedRequestPgm.xfdl | `employeeCode`, `representativeCode`★, `employeeCode`, `insuranceCompanyCode`, `employeeCode`, `applicationStatus`★, `applicationStatusType`★, `applicationSerialNumber`, `storeCode` |
| Insaorg\SawonCertF.xfdl | `isCode`(?), `insuranceCompanyCode` |
| Insaorg\SawonCertF_TEST.xfdl | `isCode`(?), `insuranceCompanyCode` |
| Insaorg\SawonDeskDutyListF.xfdl | `gbnCode`(?), `employeeCode`, `category`, `구분2`(?), `employeeCode`, `employeeCode`, `연차기준년`(?), `연차기준년도`(?) |
| Insaorg\SawonFPUpload.xfdl | `employeeCode` |
| Insaorg\SawonListF.xfdl | `category`, `employeeCode` |
| Insaorg\SawonRegPgm.xfdl | `cdDept`★, `category`, `mode`★, `employeeCode`, `category`, `employeeCode` |
| Insaorg\SawonRegPgm_My.xfdl | `category`, `employeeCode`, `category` |
| Insaorg\SawonRegPgm_S.xfdl | `cdDept`★, `category`, `mode`★, `employeeCode`, `category`, `employeeCode` |
| Insaorg\SawonWorkDayMng.xfdl | `businessUnitCode` |
| Insaorg\SocietyHYList.xfdl | `category` |
| Insaorg\StoreClassEvaluation.xfdl | `mode`★, `registrationNumber`★ |
| Insaorg\StoreClassEvaluationVer2.xfdl | `mode`★, `registrationNumber`★ |
| Insaorg\StoreCostManagement.xfdl | `category`, `applicationSerialNumber`, `storeCode` |
| Insaorg\UsesignetIedgerPgm.xfdl | `businessType`★ |
| Insaorg\WCInsuranceS.xfdl | `저장구분`(?) |
| Insaorg\boheomsaOrgMove.xfdl | `applicationStatus`★, `applicationStatusType`★, `applicationSerialNumber`, `storeCode` |

범례: `param` 매칭됨 / `param`★ 백엔드 미구현 / `param`(?) 번역 사전 미등재

## 6) 백엔드 HR 컨트롤러 엔드포인트 (참고)

| 컨트롤러 | HTTP | 경로 | @RequestParam |
|---|---|---|---|
| AgentCodeController.java | Get | `/business-unit` | `storeCode` |
| AgentCodeController.java | Get | `/by-employee` | `storeCode` |
| AgentCodeController.java | Request | `/api/v1/hr/agent-codes` | (없음) |
| EmployeeController.java | Get | `/branch-enrollment` | `baseMonth`, `storeCode` |
| EmployeeController.java | Get | `/status` | `branchCode`, `businessUnitCode`, `dateFrom`, `dateTo`, `employmentType`, `headquartersCode`, `resignedYn`, `storeCode` |
| EmployeeController.java | Get | `/{employeeCode}` | (없음) |
| EmployeeController.java | Request | `/api/v1/hr/employees` | (없음) |
| EmployeeSJInsuranceManagementController.java | Request | `/api/v1/hr/insurance-management` | (없음) |
| HrGenericController.java | Get | `/appointment-employees` | `endMonth`, `insuranceCompanyCode`, `startMonth`, `storeCode` |
| HrGenericController.java | Get | `/appointment-employees/detail` | `employeeCode` |
| HrGenericController.java | Get | `/appointments` | `endDate`, `insuranceCompanyCode`, `page`, `size`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/appointments/detail` | `serialNumber`, `storeCode` |
| HrGenericController.java | Get | `/bu-passwords` | `storeCode` |
| HrGenericController.java | Get | `/candidates` | `endDate`, `page`, `size`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/certificates` | `certificateType`, `endDate`, `startDate`, `status`, `storeCode` |
| HrGenericController.java | Get | `/continuing-education` | `employeeCode`, `endDate`, `page`, `size`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/corp-docs` | `endDate`, `page`, `size`, `startDate`, `status`, `storeCode` |
| HrGenericController.java | Get | `/court-docs` | `endDate`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/dismissals` | `employeeCode`, `endDate`, `page`, `processingStatus`, `size`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/equipment` | `storeCode` |
| HrGenericController.java | Get | `/fc-hr-forms` | `insuranceCompanyCode` |
| HrGenericController.java | Get | `/fc-income-report` | `endDate`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/guarantee-history` | `renewalTarget`, `storeCode` |
| HrGenericController.java | Get | `/guarantees` | `endDate`, `renewalTarget`, `startDate`, `status`, `storeCode` |
| HrGenericController.java | Get | `/hq-equipment` | `category`, `categoryDetail`, `endDate`, `startDate` |
| HrGenericController.java | Get | `/insurance-branch-code-hq` | `page`, `size`, `storeCode` |
| HrGenericController.java | Get | `/insurance-branch-code-request` | `applicationCategory`, `endDate`, `page`, `size`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/insurance-branch-code-request-by-store` | `endDate`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/insurance-dismissals` | `endDate`, `page`, `registrationCategory`, `size`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/insurance-it-request` | `endDate`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/insurance-transfers` | `endDate`, `insuranceCompanyCode`, `page`, `size`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/insurance-transfers/detail` | `applicationSerialNumber`, `storeCode` |
| HrGenericController.java | Get | `/mandatory-education` | `page`, `size`, `storeCode` |
| HrGenericController.java | Get | `/rents` | `endDate`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/resignations` | `endDate`, `page`, `processingStatus`, `size`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/seal-ledger` | `endDate`, `registrationCategory`, `startDate`, `storeCode` |
| HrGenericController.java | Get | `/transfers` | `applicationCategory`, `employeeCode`, `endDate`, `page`, `progressStatus`, `size`, `startDate`, `storeCode` |
| HrGenericController.java | Request | `/api/v1/hr/generic` | (없음) |
| OrganizationController.java | Get | `/association-branches` | `associationRegisteredYn`, `storeCode` |
| OrganizationController.java | Get | `/branch-contacts` | `storeCode` |
| OrganizationController.java | Get | `/business-unit-contacts` | `storeCode` |
| OrganizationController.java | Get | `/change-history` | `storeCode` |
| OrganizationController.java | Get | `/dp-history` | `storeCode` |
| OrganizationController.java | Get | `/gs-applications` | `applicationInstallment`, `applicationMonth`, `applicationYear`, `branchCode`, `headquartersCode` |
| OrganizationController.java | Get | `/insurance-branch-codes` | `closedYn`, `insuranceCompanyCode`, `storeCode` |
| OrganizationController.java | Get | `/stores` | `branchCode`, `businessUnitCode`, `channel`, `closedYn`, `companyCode`, `headquartersCode`, `storeClassification`, `storeCode`, `storeName`, `useYn` |
| OrganizationController.java | Get | `/stores/{storeCode}` | (없음) |
| OrganizationController.java | Request | `/api/v1/hr/organizations` | (없음) |