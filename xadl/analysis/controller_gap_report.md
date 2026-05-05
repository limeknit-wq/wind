# xadl ↔ 백엔드 컨트롤러 진짜 갭 리포트 (번역 매핑 적용)

## 요약

- 번역 매핑 정의됨: **113** 항목 (한국어 + XPlatform 약어)
- xadl 파라미터: **207** (분류 결과 ↓)
  - 매칭 성공: **39** — 번역된 영문이 백엔드에 존재
  - 구현 갭: **26** — 번역은 있는데 백엔드에 미존재 (★ 우선 추가 대상)
  - 미번역: **142** — 번역 테이블에 없음 (사용 빈도 낮은 것 위주)
- 백엔드 전용 파라미터: **119** — xadl에서 안 보내는 (사용 빈도 점검 필요)

---

## 1) 구현 갭 — 백엔드 추가 필요 후보 (★ 가장 actionable)

> 번역 매핑은 있는데 백엔드 `@RequestParam`에 없는 파라미터. 빈도순 정렬.

| xadl 파라미터 | 영문 (제안) | xadl 사용 | 대표 화면 |
|---|---|---:|---|
| `TABINDEX` | `tabIndex` | 22 | Account\CashDailyReportPgm.xfdl |
| `테이블명` | `tableName` | 20 | Company\IncomeCalItemMaster.xfdl |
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
| `tbl` | `tableName` | 3 | Pay\PayUpload_MegaNet.xfdl |
| `권한코드` | `authorityCode` | 1 | Company\AuthRegPgm.xfdl |
| `관리사원코드` | `managementEmployeeCode` | 1 | Mypage\CustomerRegPgm.xfdl |

_총 26개_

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
| `본부코드` | `headquartersCode` | 3 | 12 |
| `edate` | `endDate` | 3 | 27 |
| `시작일자` | `startDate` | 2 | 27 |
| `사원명` | `employeeName` | 2 | 7 |
| `계약상태` | `contractStatus` | 2 | 9 |
| `직상점포코드` | `directStoreCode` | 1 | 1 |
| `종료날짜` | `endDate` | 1 | 27 |
| `재직구분` | `employmentType` | 1 | 5 |
| `모집사원코드` | `recruitEmployeeCode` | 1 | 5 |
| `압류일련번호` | `seizureSerialNumber` | 1 | 2 |
| `시작날짜` | `startDate` | 1 | 27 |
| `CD_BRANCH` | `branchCode` | 1 | 12 |
| `사업단코드` | `businessUnitCode` | 1 | 3 |

_총 39개 (상위 50)_

## 3) 미번역 — 번역 테이블 추가 필요

> 번역 사전에 등재 안 된 파라미터. 빈도순 상위만 표시. 추가하면 1)/2)에서 재분류됨.

| 파라미터 | 사용 | 대표 화면 |
|---|---:|---|
| `작업자` | 17 | Company\MagamF_ALL.xfdl |
| `고객사발송요청코드` | 4 | Company\CustomerSMS.xfdl |
| `결과구분` | 4 | Company\CustomerSMS.xfdl |
| `항목구분` | 4 | Account\PayEtcDeduct.xfdl |
| `전송일자` | 4 | Company\CustomerSMS.xfdl |
| `메뉴코드` | 4 | Account\AccEtcSijaeMag.xfdl |
| `조회구분` | 4 | Contract\CollectRate.xfdl |
| `조회종료년월` | 3 | Pay\InsureIncomeS.xfdl |
| `SEQ` | 3 | Pay\ContractInsaExcptF.xfdl |
| `항목명` | 3 | Pay\JisaDeductPgm.xfdl |
| `분담금대상여부` | 3 | Pay\JisaDivDetail.xfdl |
| `CD_PROGRAM` | 3 | Company\AuthMenuMasterE.xfdl |
| `종료회차` | 3 | Pay\PayUploadList.xfdl |
| `적용월i` | 3 | Pay\PayCntrExlUploadF_NEW.xfdl |
| `등록사원` | 3 | Pay\FPInComeCalcDataPgm.xfdl |
| `업적년월i` | 3 | Pay\ContractInsaExcptF.xfdl |
| `시작회차` | 3 | Pay\PayUploadList.xfdl |
| `조회시작년월` | 3 | Pay\InsureIncomeS.xfdl |
| `수금지점` | 3 | Risk\IdenticalContractorDispersalContract.xfdl |
| `보험사명` | 3 | Company\IncomeCalItemMaster.xfdl |
| `신청상태구분` | 3 | Insaorg\AffiliateCompanyFire.xfdl |
| `CD_AUTHGROP` | 3 | Company\AuthEmpPgm.xfdl |
| `지급일자` | 3 | Pay\PayMasterF_JijumDetail.xfdl |
| `PAY_YYMM` | 3 | Account\EmployeeSalaryPayPgm.xfdl |
| `신청상태` | 3 | Insaorg\AffiliateCompanyFire.xfdl |
| `tabindex` | 3 | Risk\ComSaleEduTarget.xfdl |
| `iSEQNO` | 2 | Company\TableMoveList.xfdl |
| `일련번호` | 2 | Company\IncomeCalItemMaster.xfdl |
| `작업시작일자` | 2 | Risk\FPAttentionListPgm.xfdl |
| `적립구분` | 2 | Pay\PayDistributeMFSF.xfdl |
| `조회년월` | 2 | Insaorg\FPSuretyInsuranceList.xfdl |
| `신청조회종료일` | 2 | Insaorg\OrgMove_Jisa_confirm.xfdl |
| `등록자사원코드` | 2 | Insaorg\BranchGradeManage.xfdl |
| `insuCode` | 2 | Contract\ContractRegF_sa.xfdl |
| `수금번호` | 2 | Contract\CollectionUpload.xfdl |
| `지사` | 2 | Insaorg\OrgMove_Jisa_confirm.xfdl |
| `고객번호` | 2 | Mypage\CustomerRegPgm.xfdl |
| `사원` | 2 | Risk\IdenticalContractorDispersalContract.xfdl |
| `매칭여부` | 2 | Pay\PayUploadList.xfdl |
| `SP` | 2 | Pay\PayUpload_MegaNet.xfdl |

_총 142개 (상위 40)_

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

_총 119개 (상위 40)_
