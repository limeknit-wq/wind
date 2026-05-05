# xadl ↔ 백엔드 컨트롤러 진짜 갭 리포트 (번역 매핑 적용)

## 요약

- 번역 매핑 정의됨: **148** 항목 (한국어 + XPlatform 약어)
- xadl 파라미터: **207** (분류 결과 ↓)
  - 매칭 성공: **49** — 번역된 영문이 백엔드에 존재
  - 구현 갭: **44** — 번역은 있는데 백엔드에 미존재 (★ 우선 추가 대상)
  - 미번역: **114** — 번역 테이블에 없음 (사용 빈도 낮은 것 위주)
- 백엔드 전용 파라미터: **118** — xadl에서 안 보내는 (사용 빈도 점검 필요)

---

## 1) 구현 갭 — 백엔드 추가 필요 후보 (★ 가장 actionable)

> 번역 매핑은 있는데 백엔드 `@RequestParam`에 없는 파라미터. 빈도순 정렬.

| xadl 파라미터 | 영문 (제안) | xadl 사용 | 대표 화면 |
|---|---|---:|---|
| `TABINDEX` | `tabIndex` | 22 | Account\CashDailyReportPgm.xfdl |
| `테이블명` | `tableName` | 20 | Company\IncomeCalItemMaster.xfdl |
| `작업자` | `workerEmployeeCode` | 17 | Company\MagamF_ALL.xfdl |
| `MOD` | `mode` | 16 | Account\RiskAllowancesReturnPay.xfdl |
| `작업구분` | `operationType` | 13 | Contract\ContractUpload.xfdl |
| `업로드구분` | `uploadType` | 11 | Contract\CarContractUpload.xfdl |
| `BOARD_ID` | `boardId` | 10 | Community\Bo_BoardList.xfdl |
| `마감년월` | `closingMonth` | 10 | Account\AccEtcSijaeMag.xfdl |
| `작업내용` | `workContent` | 8 | Pay\InComeCalcPgm.xfdl |
| `시재구분` | `sijaeType` | 8 | Account\AccEtcSijaeMag.xfdl |
| `업무구분` | `businessType` | 7 | Company\InComeCalcPgm_Ifc.xfdl |
| `작업항목구분코드` | `workItemTypeCode` | 6 | Company\IncomeCalItemMaster.xfdl |
| `작업항목코드` | `workItemCode` | 6 | Company\IncomeCalItemMaster.xfdl |
| `NO_REGIST` | `registrationNumber` | 5 | Insaorg\BranchClassEvaluation.xfdl |
| `작업사원` | `workerEmployeeCode` | 5 | Account\AccEtcSijaeMag.xfdl |
| `상세구분` | `detailType` | 5 | Contract\CarContractUpload.xfdl |
| `발신사원코드` | `senderEmployeeCode` | 5 | Company\CustomerSMS.xfdl |
| `작업일자` | `workDate` | 5 | Contract\ContractDel.xfdl |
| `업로드번호` | `uploadNumber` | 5 | Contract\ContractUpload_batch.xfdl |
| `DB명` | `database` | 5 | Account\AccElctrTaxin.xfdl |
| `BOARD_IDX` | `boardIndex` | 5 | Community\Bo_BoardList.xfdl |
| `승인구분` | `approvalType` | 4 | Risk\IdenticalContractorDispersalContract.xfdl |
| `조직권한코드` | `orgAuthorityCode` | 4 | Community\Bo_BoardList.xfdl |
| `최종조직변경일` | `lastOrgChangeDate` | 4 | Insaorg\OrgMove.xfdl |
| `결과구분` | `resultType` | 4 | Company\CustomerSMS.xfdl |
| `항목구분` | `itemType` | 4 | Account\PayEtcDeduct.xfdl |
| `전송일자` | `sendDate` | 4 | Company\CustomerSMS.xfdl |
| `메뉴코드` | `menuCode` | 4 | Account\AccEtcSijaeMag.xfdl |
| `조회구분` | `searchType` | 4 | Contract\CollectRate.xfdl |
| `항목명` | `itemName` | 3 | Pay\JisaDeductPgm.xfdl |
| `tbl` | `tableName` | 3 | Pay\PayUpload_MegaNet.xfdl |
| `보험사명` | `insuranceCompanyName` | 3 | Company\IncomeCalItemMaster.xfdl |
| `신청상태구분` | `applicationStatusType` | 3 | Insaorg\AffiliateCompanyFire.xfdl |
| `지급일자` | `paymentDate` | 3 | Pay\PayMasterF_JijumDetail.xfdl |
| `신청상태` | `applicationStatus` | 3 | Insaorg\AffiliateCompanyFire.xfdl |
| `tabindex` | `tabIndex` | 3 | Risk\ComSaleEduTarget.xfdl |
| `등록자사원코드` | `registrantEmployeeCode` | 2 | Insaorg\BranchGradeManage.xfdl |
| `주민번호` | `residentNumber` | 2 | Company\SyAccountMst.xfdl |
| `시험일련번호` | `examSerialNumber` | 1 | Insaorg\ExamBoardRequestPgm.xfdl |
| `권한코드` | `authorityCode` | 1 | Company\AuthRegPgm.xfdl |
| `증명서코드` | `certificateCode` | 1 | Insaorg\CertificateIssuePgm_NEW.xfdl |
| `문서번호` | `documentNumber` | 1 | Insaorg\CertificateIssuePgm_NEW.xfdl |
| `관리사원코드` | `managementEmployeeCode` | 1 | Mypage\CustomerRegPgm.xfdl |
| `해촉일련번호` | `dismissalSerialNumber` | 1 | Insaorg\ResignationApplicationPgm.xfdl |

_총 44개_

## 2) 매칭 성공 (정상 — 검증용)

| xadl | 백엔드 | xadl 사용 | 백엔드 사용 |
|---|---|---:|---:|
| `점포코드` | `storeCode` | 126 | 81 |
| `업적년월` | `performanceMonth` | 126 | 18 |
| `등록사원코드` | `employeeCode` | 84 | 45 |
| `사원코드` | `employeeCode` | 83 | 45 |
| `보험사코드` | `insuranceCompanyCode` | 73 | 23 |
| `구분` | `category` | 31 | 5 |
| `NO_EMP` | `employeeCode` | 24 | 45 |
| `GBN` | `category` | 19 | 5 |
| `CD_DEPT` | `cdDept` | 14 | 3 |
| `시작년월` | `startMonth` | 13 | 2 |
| `종료년월` | `endMonth` | 13 | 2 |
| `증권번호` | `policyNumber` | 11 | 9 |
| `sdate` | `startDate` | 10 | 27 |
| `계약구분` | `contractType` | 10 | 7 |
| `gbn` | `category` | 10 | 5 |
| `ACCYYMM` | `accyymm` | 10 | 11 |
| `신청일련번호` | `applicationSerialNumber` | 9 | 1 |
| `기준년월` | `baseMonth` | 8 | 15 |
| `적용년월` | `applicationMonth` | 6 | 1 |
| `empCode` | `employeeCode` | 6 | 45 |
| `대표코드` | `representativeCode` | 5 | 1 |
| `ISRCORPCD` | `insuranceCompanyCode` | 5 | 23 |
| `지급년월` | `paymentMonth` | 5 | 2 |
| `종료일자` | `endDate` | 5 | 27 |
| `적용월` | `applicationMonth` | 4 | 1 |
| `sGbn` | `category` | 4 | 5 |
| `조회종료년월` | `endMonth` | 3 | 2 |
| `SEQ` | `serialNumber` | 3 | 1 |
| `본부코드` | `headquartersCode` | 3 | 12 |
| `조회시작년월` | `startMonth` | 3 | 2 |
| `edate` | `endDate` | 3 | 27 |
| `일련번호` | `serialNumber` | 2 | 1 |
| `조회년월` | `baseMonth` | 2 | 15 |
| `신청조회종료일` | `endDate` | 2 | 27 |
| `시작일자` | `startDate` | 2 | 27 |
| `사원명` | `employeeName` | 2 | 7 |
| `신청조회시작일` | `startDate` | 2 | 27 |
| `계약상태` | `contractStatus` | 2 | 9 |
| `등록종료일` | `endDate` | 1 | 27 |
| `직상점포코드` | `directStoreCode` | 1 | 1 |
| `종료날짜` | `endDate` | 1 | 27 |
| `재직구분` | `employmentType` | 1 | 5 |
| `등록시작일` | `startDate` | 1 | 27 |
| `모집사원코드` | `recruitEmployeeCode` | 1 | 5 |
| `압류일련번호` | `seizureSerialNumber` | 1 | 2 |
| `시작날짜` | `startDate` | 1 | 27 |
| `CD_BRANCH` | `branchCode` | 1 | 12 |
| `사업단코드` | `businessUnitCode` | 1 | 3 |
| `bonbuCode` | `headquartersCode` | 1 | 12 |

_총 49개 (상위 50)_

## 3) 미번역 — 번역 테이블 추가 필요

> 번역 사전에 등재 안 된 파라미터. 빈도순 상위만 표시. 추가하면 1)/2)에서 재분류됨.

| 파라미터 | 사용 | 대표 화면 |
|---|---:|---|
| `고객사발송요청코드` | 4 | Company\CustomerSMS.xfdl |
| `분담금대상여부` | 3 | Pay\JisaDivDetail.xfdl |
| `CD_PROGRAM` | 3 | Company\AuthMenuMasterE.xfdl |
| `종료회차` | 3 | Pay\PayUploadList.xfdl |
| `적용월i` | 3 | Pay\PayCntrExlUploadF_NEW.xfdl |
| `등록사원` | 3 | Pay\FPInComeCalcDataPgm.xfdl |
| `업적년월i` | 3 | Pay\ContractInsaExcptF.xfdl |
| `시작회차` | 3 | Pay\PayUploadList.xfdl |
| `수금지점` | 3 | Risk\IdenticalContractorDispersalContract.xfdl |
| `CD_AUTHGROP` | 3 | Company\AuthEmpPgm.xfdl |
| `PAY_YYMM` | 3 | Account\EmployeeSalaryPayPgm.xfdl |
| `iSEQNO` | 2 | Company\TableMoveList.xfdl |
| `작업시작일자` | 2 | Risk\FPAttentionListPgm.xfdl |
| `적립구분` | 2 | Pay\PayDistributeMFSF.xfdl |
| `insuCode` | 2 | Contract\ContractRegF_sa.xfdl |
| `수금번호` | 2 | Contract\CollectionUpload.xfdl |
| `지사` | 2 | Insaorg\OrgMove_Jisa_confirm.xfdl |
| `고객번호` | 2 | Mypage\CustomerRegPgm.xfdl |
| `사원` | 2 | Risk\IdenticalContractorDispersalContract.xfdl |
| `매칭여부` | 2 | Pay\PayUploadList.xfdl |
| `SP` | 2 | Pay\PayUpload_MegaNet.xfdl |
| `conNum` | 2 | Contract\ContractRegF_sa.xfdl |
| `수금반영일자` | 2 | Contract\CollectionUpload.xfdl |
| `보종상세코드` | 2 | Account\PayEtcDeductMaster.xfdl |
| `crtNo` | 2 | Contract\ContractRegF_sa.xfdl |
| `YN_CLOSE` | 2 | Account\JisaOperCostReqPgm.xfdl |
| `송금상태` | 2 | Account\YearEndTaxAdjustmentRefund.xfdl |
| `NO_MODIFY` | 2 | Company\StaffInsuranceCharge.xfdl |
| `처리구분` | 2 | Contract\CollectionUpload.xfdl |
| `년도` | 2 | Account\YearEndTaxAdjustmentRefund.xfdl |
| `INITEMGBCD` | 2 | Company\IncomeCalItemMaster.xfdl |
| `작업종료일자` | 2 | Risk\FPAttentionListPgm.xfdl |
| `isCode` | 2 | Insaorg\SawonCertF.xfdl |
| `적용일자` | 2 | Risk\RMSDataUploadF.xfdl |
| `항목타입` | 2 | Pay\PayUpload_MegaNet.xfdl |
| `지사코드` | 2 | Pay\JijumPayListMasterViewPoint.xfdl |
| `작업용도` | 2 | Pay\InsureIncomeS.xfdl |
| `보종코드` | 2 | Account\PayEtcDeductMaster.xfdl |
| `분담금반영유형s` | 2 | Pay\JisaDivDetail.xfdl |
| `탭구분` | 2 | Account\AccElctrTaxin.xfdl |

_총 114개 (상위 40)_

## 4) 백엔드 전용 — xadl에서 안 보냄

> 백엔드가 받는데 xadl 화면이 보내지 않는 파라미터. 미번역 매핑 누락이거나 미사용 가능성.

| 파라미터 | 백엔드 사용 | 대표 컨트롤러 |
|---|---:|---|
| `size` | 54 | MyPageController.java |
| `page` | 54 | MyPageController.java |
| `contractDateTo` | 14 | StatsController.java |
| `contractDateFrom` | 14 | StatsController.java |
| `paymentMethod` | 8 | StatsController.java |
| `status` | 7 | HrGenericController.java |
| `insurerCode` | 7 | StatsController.java |
| `insurerType` | 7 | StatsController.java |
| `contractorName` | 6 | CollectionController.java |
| `subBranchCode` | 5 | CommissionPaymentBranchDetailController.java |
| `contractor` | 5 | CollectionController.java |
| `insuranceTypeCode` | 5 | ContractClosingController.java |
| `keyword` | 5 | ComplaintController.java |
| `includeSubOrg` | 5 | StatsController.java |
| `orgLevel` | 5 | StatsController.java |
| `collectionEmployeeCode` | 5 | CollectionController.java |
| `insuredName` | 5 | ContractClosingController.java |
| `progressStatus` | 4 | EmployeeSJInsuranceManagementController.java |
| `teamCode` | 4 | CommissionSummaryController.java |
| `collectionStatus` | 4 | CollectionController.java |
| `productType` | 4 | StatsController.java |
| `cdBranch` | 4 | ProfitLossController.java |
| `insured` | 3 | ContractController.java |
| `dateTo` | 3 | EmployeeController.java |
| `dateFrom` | 3 | EmployeeController.java |
| `excludePayment` | 3 | TransferFundStatementController.java |
| `managementMode` | 3 | ContractClosingController.java |
| `insuranceType` | 2 | StatsController.java |
| `processingStatus` | 2 | HrGenericController.java |
| `commissionGrade` | 2 | TransferFundStatementController.java |
| `performanceMonthFrom` | 2 | MyPageController.java |
| `caseNumber` | 2 | HoldPersonController.java |
| `org` | 2 | AutoContractController.java |
| `performanceMonthTo` | 2 | MyPageController.java |
| `calculationMonth` | 2 | ContractSubController.java |
| `confirmedMonth` | 2 | TaxInvoiceController.java |
| `centerCode` | 2 | CommissionSummaryController.java |
| `cdDivision` | 2 | ProfitLossController.java |
| `closedYn` | 2 | OrganizationController.java |
| `renewalTarget` | 2 | HrGenericController.java |

_총 118개 (상위 40)_
