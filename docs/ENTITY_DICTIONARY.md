# MegaLife 엔티티 사전 (Entity Dictionary)

> **프로젝트**: MegaLife 보험 대리점 관리 시스템
> **총 엔티티 수**: 약 1,614개 (9개 모듈)
> **작성일**: 2026-04-02

---

## 목차

1. [module-0-common](#module-0-common-공통-133개) - 공통
2. [module-1-board](#module-1-board-게시판-72개) - 게시판
3. [module-2-hr](#module-2-hr-인사조직-214개) - 인사/조직
4. [module-3-contract](#module-3-contract-계약관리-433개) - 계약관리
5. [module-5-commission](#module-5-commission-수수료마감-421개) - 수수료/마감
6. [module-6-accounting](#module-6-accounting-경리회계-87개) - 경리/회계
7. [module-7-compliance](#module-7-compliance-준법감시-68개) - 준법감시/리스크
8. [module-8-auto](#module-8-auto-자동차보험-14개) - 자동차보험
9. [module-9-system](#module-9-system-시스템-172개) - 시스템/문서

---

## module-0-common (공통, 133개)

공용코드, 마스터 데이터, 메시징 등 전 모듈에서 공통으로 사용하는 엔티티

### 공용코드/참조데이터

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `CommonCode` | `공용코드` | 시스템 전체 공용코드 마스터 (대표코드+상세코드) |
| `CommonCodeOS` | `공용코드_임시` | 공용코드 임시 테이블 |
| `CommonCodeOS2` | `공용코드_임시2` | 공용코드 임시 테이블 2 |
| `GHOInfo` | `공휴일_정보` | 공휴일 정보 관리 |
| `DR` | `달력` | 달력/영업일 관리 |
| `ChBMaster` | `채번마스터` | 각종 채번(일련번호) 관리 마스터 |
| `Lunar2solar` | `lunar2solar` | 음력-양력 변환 테이블 |
| `MCALENDA` | `M_CALENDA` | 모바일 캘린더 |

### 상품/보종

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ProductCode` | `상품코드` | 보험 상품코드 마스터 |
| `ProductCodeOGO` | `상품코드_이관용` | 상품코드 데이터 이관용 |
| `ProductInsuranceTypeMaster` | `상품보종마스터` | 상품별 보종(보험종류) 마스터 |
| `ProductInsuranceCompanyBy` | `상품보험사별` | 보험사별 상품 매핑 |
| `ProductBGHOSHistory` | `상품비교확인서_이력` | 상품 비교 확인서 이력 |
| `InsuranceTypeJR` | `보종정리` | 보종(보험종류) 정리 테이블 |
| `CpINSURANCEPRODUCT` | `CP_INSURANCE_PRODUCT` | 보험 상품 참조 테이블 |

### 사원/조직 (공통)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `Employee` | `사원마스터$$` | 사원 마스터 (공통모듈 참조용, 110+ 필드) |
| `EmployeeAccountInfo` | `사원_계좌정보$$` | 사원 계좌 정보 |
| `EmployeeBGHistory` | `사원_분급이력` | 사원 분급(등급) 변경 이력 |
| `EmployeeCommissionDGHistory` | `사원수수료등급이력` | 사원 수수료 등급 변경 이력 |
| `EmployeeOrganizationOD20191113` | `사원조직이동_20191113$` | 사원 조직 이동 기록 |
| `EmployeeChGEducationInfo` | `사원출근교육정보` | 사원 출근/교육 정보 |
| `EmployeeByJNameSIssueChBMaster` | `사원별증명서발급_채번마스터` | 사원별 증명서 발급 채번 |
| `EmployeeNGDetailInfo` | `사원_내근상세정보` | 내근직 사원 상세 정보 |

### 등급 관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `MaintenanceDG` | `유지등급` | 유지 등급 기준 테이블 |
| `AccumulationDG` | `적립등급` | 적립 등급 기준 테이블 |
| `OBDG` | `일반등급` | 일반 등급 기준 테이블 |
| `PositionJBChK` | `직급_중복체크` | 직급 중복 체크 |

### 유지율

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `MaintenanceRateHISV3` | `유지율_HIS_V3` | 유지율 이력 (V3) |
| `SHJMaintenanceRate201904TEMP` | `신확정유지율201904_TEMP` | 신확정 유지율 임시 (2019.04) |
| `SHJMaintenanceRate201905TEMP` | `신확정유지율201905_TEMP` | 신확정 유지율 임시 (2019.05) |

### 전자서명

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `JJSName` | `전자서명` | 전자서명 마스터 |
| `JJSNameConsentDetail2` | `전자서명_동의내역` | 전자서명 동의 내역 |
| `JJSNameBOOJExceptionDS` | `전자서명_본인인증예외대상` | 전자서명 본인인증 예외 대상 |
| `JJSNameKCBLOGREQ` | `전자서명_KCB_LOG_REQ` | KCB 본인인증 요청 로그 |
| `JJSNameKCBLOGRES` | `전자서명_KCB_LOG_RES` | KCB 본인인증 응답 로그 |

### 증명서 발급

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `JNameSIssueSO` | `증명서_발급승인` | 증명서 발급 승인 |
| `JNameSIssueSO2` | `증명서발급승인` | 증명서 발급 승인 (v2) |
| `JNameSIssueApplication` | `증명서발급신청` | 증명서 발급 신청 |
| `JNameSGJRO` | `증명서결제라인` | 증명서 결재 라인 |

### 메시징/푸시

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `MESSAGERECEIVE` | `MESSAGE_RECEIVE` | 메시지 수신 |
| `MESSAGESend` | `MESSAGE_SEND` | 메시지 발신 |
| `MPush` | `M_PUSH` | 모바일 푸시 알림 |
| `MSYSTEMLOG` | `M_SYSTEMLOG` | 시스템 로그 |
| `MUSERINFODEVICE` | `M_USERINFO_DEVICE` | 사용자 디바이스 정보 |
| `UmsStatDay` | `ums_stat_day` | UMS 일별 통계 |
| `UmsStatMon` | `ums_stat_mon` | UMS 월별 통계 |
| `UmsData` | `ums_data` | UMS 발송 데이터 |
| `UmsLog` | `ums_log` | UMS 발송 로그 |
| `MJBSBSResultHistory` | `문자발송_발송결과이력` | 문자 발송 결과 이력 |

### 보험사 입보/관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `InsuranceCompanyByOBOGJG` | `보험사별_입보_예금질권` | 보험사별 입보 - 예금질권 |
| `InsuranceCompanyByOBOHGuarantee` | `보험사별_입보_이행보증` | 보험사별 입보 - 이행보증 |
| `InsuranceCompanyByOBOHGuaranteeDChInsuranceGO` | `보험사별_입보_이행보증대체보험가입` | 이행보증 대체 보험 가입 |
| `InsuranceCompanyByOBKDStatus2` | `보험사별_입보_콘도현황` | 보험사별 입보 콘도 현황 |
| `InsuranceCompanyComplaint` | `보험사민원` | 보험사 민원 관리 |
| `InsuranceCompanyComplaintSName` | `보험사민원_생명` | 생명보험사 민원 |
| `SBInsuranceCompanyComplaint` | `손보보험사민원` | 손해보험사 민원 |
| `SNameInsuranceCompanyComplaint` | `생명보험사민원` | 생명보험사 민원 |

### 보험상품 비교설명확인서

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `InsuranceProductBGSNameHOSMR` | `보험상품비교설명확인서_목록` | 보험상품 비교설명확인서 목록 |
| `InsuranceProductBGSNameHOSDetail` | `보험상품비교설명확인서_상세` | 보험상품 비교설명확인서 상세 |
| `InsuranceProductBGSNameHOSChBPO` | `보험상품비교설명확인서_첨부파일` | 보험상품 비교설명확인서 첨부파일 |

### 신계약/분급

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `SContractMaster` | `신계약마스터` | 신계약 마스터 |
| `SContractMasterUpload` | `신계약마스터_업로드` | 신계약 마스터 업로드 |
| `BGDSBaseData` | `분급대상_기초자료` | 분급 대상 기초 자료 |

### 업로드/인터페이스

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `UploadPattern` | `업로드패턴` | 데이터 업로드 패턴 정의 |
| `OSDOTGJ` | `엑셀데이터검증` | 엑셀 데이터 검증 |
| `OSSByRPTType` | `원수사별레포트구분` | 원수사별 레포트 구분 |
| `OSSByRPTCode` | `원수사별레포트코드` | 원수사별 레포트 코드 |
| `InterfaceContractMaintenanceRateInsuranceCompanyItemBy` | `Interface_계약_유지율_보험사항목별` | 인터페이스 - 계약 유지율 보험사 항목별 |

### 소득정산

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `OSSBySDSettlementItemGSS` | `원수사별소득정산항목_계산식` | 원수사별 소득정산 항목 계산식 |
| `OSSBySDSettlementItemGSSHistory` | `원수사별소득정산항목_계산식_이력` | 소득정산 항목 계산식 이력 |
| `SDSettlementItemCodeMCh` | `소득정산항목코드매칭` | 소득정산 항목 코드 매칭 |

### 통계/기타

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `StatisticsStoreBySContractTarget` | `통계_점포별신계약목표` | 점포별 신계약 목표 통계 |
| `StatisticsBranchByBusinessPlan` | `통계_지사별사업계획` | 지사별 사업계획 |
| `StatisticsBranchByBusinessPlanClosing` | `통계_지사별사업계획_마감` | 지사별 사업계획 마감 |
| `PolicyNumber2ByOCh` | `증권번호별월초` | 증권번호별 월초 데이터 |
| `MOOMJManagement` | `메인이미지관리` | 메인 페이지 이미지 관리 |
| `MFCRK` | `M_FC랭킹` | FC(설계사) 랭킹 |
| `MkKNOWSHARING` | `MK_KNOWSHARING` | 지식 공유 게시물 |
| `MkKNOWSHARINGFile` | `MK_KNOWSHARING_FILE` | 지식 공유 첨부파일 |
| `MkKNOWSHARINGPOINT` | `MK_KNOWSHARING_POINT` | 지식 공유 포인트 |
| `MkKNOWSHARINGCOMMENT` | `MK_KNOWSHARING_COMMENT` | 지식 공유 댓글 |

### HU (인사 기본정보)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `HuPERSON` | `HU_PERSON` | 인사 기본 정보 |
| `HuPERSONHis` | `HU_PERSON_HIS` | 인사 정보 이력 |
| `HuPERSONMst` | `HU_PERSON_MST` | 인사 마스터 |
| `HuPERSOND` | `HU_PERSOND` | 인사 상세 |
| `HuEMPLOYEHISTORY` | `HU_EMPLOYE_HISTORY` | 고용 이력 |
| `HuFAMILYINFO` | `HU_FAMILYINFO` | 가족 정보 |
| `HuLICENSEHISTORY` | `HU_LICENSE_HISTORY` | 자격/면허 이력 |

### DB계약

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `DBContractRST` | `DB계약_리스트` | DB계약 리스트 |
| `DBContractRSTOS` | `DB계약_리스트_임시` | DB계약 리스트 임시 |
| `DBContractJSMaster` | `DB계약_접수마스터` | DB계약 접수 마스터 |
| `DBContractJSDetail` | `DB계약_접수상세` | DB계약 접수 상세 |

### 기타

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `DJOInsuranceType` | `더조은_보종` | 더조은 보종 |
| `DJORefundRate` | `더조은_환수율` | 더조은 환수율 |
| `DongyangLifeGJDataBSH` | `동양생명_검증자료_백성흠` | 동양생명 검증 자료 |
| `RONCommission2DateSJMR` | `라이나_위촉일자수정목록` | 라이나 위촉일자 수정 목록 |
| `RichEmployeeMChOG` | `리치사원매칭_이관` | 리치 사원 매칭 이관 |
| `SamsungLifeInsuranceTypeGBOOCh` | `삼성생명_보종값반영요청` | 삼성생명 보종값 반영 요청 |
| `HanaLifeRegistrationSubBranchCodeStatus2230607` | `하나생명_등록지점코드_현황_230607` | 하나생명 등록 지점코드 현황 |
| `AgentCodeSJDS` | `사용인코드삭제대상` | 사용인코드 삭제 대상 |
| `AgentCodeJORDS` | `사용인코드재입력대상` | 사용인코드 재입력 대상 |
| `KMSPolicyNumber2MCSJJJ` | `커미션_증권번호_MC성적조정` | 커미션 증권번호 MC 성적조정 |
| `MJPerformanceContractOMegaPaymentRate` | `모집성과계약_오메가지급율` | 모집성과 오메가 지급율 |
| `DvBUSINESSPlan` | `DV_BUSINESS_PLAN` | 사업 계획 |
| `DvBUSINESSPlanCLOSE` | `DV_BUSINESS_PLAN_CLOSE` | 사업 계획 마감 |
| `Org` | `ORG` | 조직 테이블 |
| `SyTOBSP` | `sy_테이블스펙` | 테이블 스펙 |
| `QFPDSJ` | `QFP대상자$$` | QFP 대상자 |
| `MZFTSENDTRAN` | `MZFTSENDTRAN` | 이체 전송 트랜잭션 |
| `MZFTSENDLOG` | `MZFTSENDLOG` | 이체 전송 로그 |
| `NGEmployeeHG` | `내근사원휴가` | 내근 사원 휴가 |
| `PersonInfoList` | `PersonInfoList` | 개인정보 목록 |
| `JMDDJORCh` | `직무담당자연락처` | 직무 담당자 연락처 |
| `NameD` | `명단` | 명단 |
| `SBJOO` | `생보작업용` | 생보 작업용 임시 테이블 |
| `ETCInsuranceCompanyJBHS` | `ETC_보험사중복합산` | 보험사 중복 합산 |
| `KcarGeyak` | `kcar_geyak` | K-Car 계약 |

---

## module-1-board (게시판, 72개)

사내 게시판, 공지사항, 댓글, 영상, 점수 등 커뮤니티 기능

### 게시판 (56개 게시판)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `BoBOARD00001` ~ `BoBOARD00056` | `BO_BOARD_00001` ~ `BO_BOARD_00056` | 게시판 #1~#56 (회사공지, BU게시판, 본부게시판, 상품교육, 업무연락 등 용도별 게시판) |
| `BoBOARD0003000` | `BO_BOARD_00030_00` | 30번 게시판 하위 |
| `BoBOARD41` | `BO_BOARD41` | 41번 게시판 (별도) |

### 게시판 관리/부가기능

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `BoBOARDMenu` | `BO_BOARD_MENU` | 게시판 메뉴 관리 |
| `BoBOARDHis` | `BO_BOARD_HIS` | 게시판 이력 |
| `BoBOARDIsRead` | `BO_BOARD_IS_READ` | 게시글 읽음 여부 |
| `BoBOARDCOMMENT` | `BO_BOARD_COMMENT` | 게시판 댓글 |
| `BoREPLYCOMMENT` | `BO_REPLY_COMMENT` | 대댓글 |
| `BoREPLYCOMMENTFile` | `BO_REPLY_COMMENT_FILE` | 대댓글 첨부파일 |
| `BoBOARDPayEx` | `BO_BOARD_PayEx` | 게시판 급여 예시 |
| `BoBOARDREQUEST` | `BO_BOARD_REQUEST` | 게시판 요청 |
| `BoSCORE` | `BO_SCORE` | 평가 점수 |
| `BoVIDEO` | `BO_VIDEO` | 영상 게시물 |
| `BoJRProductRST` | `BO_주력상품리스트` | 주력상품 리스트 |
| `BoJRProductRSTChBPO` | `BO_주력상품리스트_첨부파일` | 주력상품 리스트 첨부파일 |
| `BpStoreByTarget` | `BP_점포별목표` | 점포별 목표 |
| `BrApplyPremiumrateNotice` | `BR_APPLY_PREMIUMRATE_NOTICE` | 적용 보험료율 공지 |

---

## module-2-hr (인사/조직, 214개)

사원 마스터, 조직 관리, 점포 관리, 프로모션 등 인사/조직 전반

### 사원 마스터

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `Employee` | `사원마스터$$` | **핵심** - 사원 마스터 (110+ 필드: 성명, 주민번호, 직급, 소속, 계좌 등) |
| `EmployeeMasterOHH` | `사원마스터_암호화` | 사원마스터 암호화 버전 |
| `EmployeeMasterOOOG` | `사원마스터$$_일일이관` | 사원마스터 일일 이관 |
| `EmployeeDetail1` | `사원_상세1` | 사원 상세 정보 1 |
| `EmployeeDetail2` | `사원_상세2` | 사원 상세 정보 2 |

### 사원 위촉/입사/퇴사

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `EmployeeCommissionRelatedDocument` | `사원_위촉관련서류` | 위촉 관련 서류 관리 |
| `EmployeeCommission2ManagementMaster` | `사원_위촉관리_마스터` | 위촉 관리 마스터 |
| `EmployeeCommission2ManagementApplication` | `사원_위촉관리_신청` | 위촉 관리 신청 |
| `EmployeeCommissionDocument` | `사원_위촉서류` | 위촉 서류 |
| `EmployeeCommission2ContractSJSHistory` | `사원_위촉계약서접수이력` | 위촉 계약서 접수 이력 |
| `EmployeeOSRelatedDocument` | `사원_입사관련서류` | 입사 관련 서류 |
| `EmployeeOSApplicationS` | `사원_입사신청서` | 입사 신청서 |
| `EmployeeOSApplicationSSOHistory` | `사원_입사신청서_승인이력` | 입사 신청서 승인 이력 |
| `EmployeeOSApplicationSOCh` | `사원_입사신청서요청` | 입사 신청서 요청 |
| `EmployeeTSApplicationSOCh` | `사원_퇴사신청서요청` | 퇴사 신청서 요청 |
| `EmployeeTByCommission2DSJ` | `사원_특별위촉대상자` | 특별 위촉 대상자 |

### 사원 교육

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `EducationEmployeeMaster` | `교육_사원마스터` | 교육 사원 마스터 |
| `EmployeeEducationManagement` | `사원_교육관리` | 사원 교육 관리 |
| `EmployeeEducationManagementMaster` | `사원_교육관리_마스터` | 교육 관리 마스터 |
| `EmployeeEducationCompletionHistory` | `사원_교육이수이력` | 교육 이수 이력 |
| `EmployeeBSEducationManagement` | `사원_보수교육관리` | 보수 교육 관리 |
| `EmployeeBSEducationHistory` | `사원_보수교육이력` | 보수 교육 이력 |
| `EmployeeOMEducationManagement` | `사원_의무교육관리` | 의무 교육 관리 |
| `EmployeeSOBEducationApplicationJInfo` | `사원_사이버교육신청자정보` | 사이버 교육 신청자 정보 |
| `EmployeeSOBEducationOJ` | `사원_사이버교육일정` | 사이버 교육 일정 |

### 사원 계좌/급여

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `EmployeeAccountInfo` | `사원_계좌정보$$` | 사원 계좌 정보 |
| `EmployeeNGSalaryManagement` | `사원_내근_급여관리` | 내근직 급여 관리 |
| `EmployeeNGSalaryMaster` | `사원_내근_급여마스터` | 내근직 급여 마스터 |
| `EmployeeNGGBGManagement` | `사원_내근_기본급관리` | 내근직 기본급 관리 |
| `EmployeeNGSalaryNameSS` | `사원_내근급여명세서` | 내근직 급여 명세서 |
| `EmployeeWithholdingCollection2` | `사원_원천징수` | 원천징수 |
| `EmployeeWithholdingCollection2ReceiptIssue` | `사원_원천징수영수증발급` | 원천징수 영수증 발급 |
| `EmployeeGRJSalary` | `사원_근로자급여` | 근로자 급여 |

### 사원 인사관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `EmployeeTransferManagement` | `사원_전출입관리` | 사원 전출/전입 관리 |
| `EmployeeFamily` | `사원_가족관계` | 사원 가족 관계 |
| `EmployeeCareer` | `사원_경력상벌사항` | 경력/상벌 사항 |
| `EmployeeQualification` | `사원_자격면허취득이력` | 자격/면허 취득 이력 |
| `EmployeeRewardPenalty` | `사원_상벌` | 상벌 기록 |
| `EmployeeRewardPenaltyMatter` | `사원_상벌사항` | 상벌 사항 상세 |
| `PositionChangeHistory` | `사원_직급변경이력` | 직급 변경 이력 |
| `EmployeeJChChangeManagement` | `사원_직책변경관리` | 직책 변경 관리 |
| `EmployeeOSOOJManagement` | `사원_인사유의자관리` | 인사 유의자 관리 |
| `EmployeeOSOJP` | `사원_인사일정표` | 인사 일정표 |
| `EmployeeHDJJManagement` | `사원_활동중지관리` | 활동 중지 관리 |
| `EmployeeNGContractJManagement` | `사원_내근_계약직관리` | 내근 계약직 관리 |
| `EmployeeNGPerformanceManagement` | `사원_내근_성과관리` | 내근 성과 관리 |
| `EmployeeNGOChSDManagement` | `사원_내근_연차수당관리` | 내근 연차수당 관리 |
| `EmployeeNGOSOD` | `사원_내근_인사이동` | 내근 인사이동 |
| `EmployeeNGHJManagement` | `사원_내근_휴직관리` | 내근 휴직 관리 |
| `EmployeeNGSGSH` | `사원_내근_승급상훈` | 내근 승급/상훈 |
| `EmployeeNGSJDSJManagement` | `사원_내근_승진대상자관리` | 내근 승진 대상자 관리 |

### 사원 보험사/사용인코드

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `EmployeeUserInfo` | `사원_사용인코드` | **UI: 사용인코드 관리** - 보험사별 사용인(에이전트) 코드 |
| `EmployeeAgentCodeLog` | `사원_사용인코드_Log` | 사용인코드 변경 로그 |
| `EmployeeAgentCodeBusinessD` | `사원_사용인코드_사업단` | 사업단별 사용인코드 |
| `EmployeeAgentCodeSGUpload` | `사원_사용인코드_신규업로드` | 사용인코드 신규 업로드 |
| `EmployeeAgentGManagement` | `사원_사용인감관리` | 사용인감 관리 |
| `EmployeeAgentGDJ` | `사원_사용인감대장` | 사용인감 대장 |
| `EmployeeInsuranceCompanySSOD` | `사원_보험사소속이동` | 보험사 소속 이동 |
| `EmployeeInsuranceCompanySSODDetail` | `사원_보험사소속이동상세` | 보험사 소속 이동 상세 |
| `EmployeeInsuranceCompanyByCommission2Document` | `사원_보험사별위촉서류` | 보험사별 위촉 서류 |
| `EmployeeFPCodeRegistrationApplication` | `사원_FP코드등록신청` | FP코드 등록 신청 |

### 사원 기타

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `EmployeeSGSSOJH` | `사원_설계사신용조회` | 설계사 신용 조회 |
| `EmployeeCommissionGSOS` | `사원_수수료계산요소` | 수수료 계산 요소 |
| `EmployeeSHMaster` | `사원_시험마스터` | 시험 마스터 |
| `EmployeeSHJS` | `사원_시험접수` | 시험 접수 |
| `EmployeeSContractORJJ` | `사원_신계약입력정지` | 신계약 입력 정지 |
| `EmployeeOChManagement` | `사원_연차관리` | 연차 관리 |
| `EmployeeHGApplication` | `사원_휴가신청` | 휴가 신청 |
| `EmployeeHGHistory` | `사원_휴가이력` | 휴가 이력 |
| `EmployeeChBPO` | `사원_첨부파일` | 사원 첨부파일 |
| `EmployeeChRHistory` | `사원_출력이력` | 출력 이력 |
| `EmployeePOUpload` | `사원_파일업로드` | 파일 업로드 |
| `EmployeeRJTOOApplication` | `사원_리조트예약신청` | 리조트 예약 신청 |
| `EmployeeDocument2SendReceiveManagement` | `사원_문서수발관리` | 문서 수발 관리 |
| `EmployeeBMManagement` | `사원_법무관리` | 법무 관리 |
| `EmployeeBODocumentApplication` | `사원_법인서류신청` | 법인 서류 신청 |
| `EmployeeSJInsuranceManagement` | `사원_산재보험관리` | 산재보험 관리 |
| `EmployeeJInfoJ` | `사원_재정보증` | 재정 보증 |
| `EmployeeFPOBManagement` | `사원_FP입보관리` | FP 입보 관리 |
| `EmployeeContractHJTB` | `사원_계약해지통보` | 계약 해지 통보 |
| `EmployeeJointWork` | `사원_JointWork` | Joint Work 관리 |

### 사원 제재/해촉

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `EmployeeSanctionHistoryManagement` | `사원_제재이력관리` | 제재 이력 관리 |
| `EmployeeSanctionHistoryManagerSummary` | `사원_제재이력_관리자집계` | 제재 이력 관리자 집계 |
| `EmployeeSanctionHistoryManagerChBHistory` | `사원_제재이력_관리자처분이력` | 관리자 처분 이력 |
| `EmployeeSanctionHistoryManagementPolicyNumberDetail` | `사원_제재이력관리_증번상세` | 제재 이력 증번 상세 |
| `EmployeeHChJManagement` | `사원_해촉자관리` | 해촉자 관리 |
| `EmployeeHChJManagementDetail` | `사원_해촉자관리_상세` | 해촉자 관리 상세 |
| `EmployeeHChJManagementInsuranceCompany` | `사원_해촉자관리_보험사` | 해촉자 관리 - 보험사 |
| `EmployeeHChJManagementInsuranceCompanyProcessing` | `사원_해촉자관리_보험사처리` | 해촉자 보험사 처리 |

### 사원 평가

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `EmployeePGManagementDRFPQualification` | `사원_평가관리_독립FP자격` | 독립 FP 자격 평가 |
| `EmployeePGManagementMTQualification` | `사원_평가관리_멘토자격` | 멘토 자격 평가 |
| `EmployeePGManagementMTPG` | `사원_평가관리_멘티평가` | 멘티 평가 |
| `EmployeeTeamJDGChangeHistory` | `사원_팀장등급_변경이력` | 팀장 등급 변경 이력 |
| `EmployeeChJOJDS` | `사원_최저업적대상` | 최저 업적 대상 |
| `EmployeeOQualificationApplicationManagement` | `사원_유자격신청관리` | 유자격 신청 관리 |

### 사원 점포이동

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `EmployeeStoreChangeHistory` | `사원점포변경이력` | 사원 점포 변경 이력 |
| `EmployeeStoreChangeHistorySOProcessing` | `사원점포변경이력_승인처리` | 점포 변경 승인 처리 |
| `EmployeeStoreODApplication` | `사원점포이동_신청` | 점포 이동 신청 |
| `EmployeeStoreODDetail` | `사원점포이동_상세` | 점포 이동 상세 |

### 점포(Store) 관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `StoreMaster` | `점포마스터` | **UI: 조직현황** - 점포(지사/지점/팀) 마스터 |
| `StoreAccountMaster` | `점포_계좌마스터` | 점포 계좌 마스터 |
| `StoreAccountInfo` | `점포_계좌정보` | 점포 계좌 정보 |
| `StoreAssetEquipmentManagement` | `점포_자산비품관리` | 점포 자산/비품 관리 |
| `StoreContractSHistory` | `점포_계약서이력` | 점포 계약서 이력 |
| `StoreCodeMatching` | `점포코드매칭` | 점포 코드 매칭 |
| `StoreChangeHistory` | `점포변경이력` | 점포 변경 이력 |
| `StoreDPHistory` | `점포_대표이력` | 점포 대표 이력 |
| `StoreDGSJ` | `점포_등급사정` | 점포 등급 사정 |
| `StoreEducationOJ` | `점포_교육일정` | 점포 교육 일정 |
| `StoreEducationResult` | `점포_교육결과` | 점포 교육 결과 |
| `StoreInsuranceCompanyDDJ` | `점포_보험사담당자` | 점포 보험사 담당자 |
| `StoreInsuranceCompanySubBranchCodeApplicationMaster` | `점포_보험사지점코드신청_마스터` | 보험사 지점코드 신청 |
| `StoreRentMaster` | `점포_임대료_마스터` | 점포 임대료 마스터 |
| `StoreRentPaymentItem` | `점포_임대료_지급항목` | 임대료 지급 항목 |
| `StoreRentStatistics` | `점포_임대료_통계` | 임대료 통계 |
| `StoreRuleManagement` | `점포_규정관리` | 점포 규정 관리 |
| `StoreOSSRegistrationBranchCode` | `점포_원수사등록지사코드` | 원수사 등록 지사코드 |
| `StoreOChInfo` | `점포_임차정보` | 점포 임차 정보 |
| `StoreJSGG` | `점포_전산기기` | 점포 전산 기기 |
| `StoreTSGG` | `점포_통신기기` | 점포 통신 기기 |
| `StoreHeadquartersByOMChJB` | `점포_본부별업무추진비` | 본부별 업무 추진비 |

### 조직(OG) 관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `OgDept` | `OG_DEPT` | 조직 부서 |
| `OgDeptMst` | `OG_DEPT_MST` | 조직 부서 마스터 |
| `OgDeptHis` | `OG_DEPT_HIS` | 조직 부서 이력 |
| `OgEmployeeMaster` | `OG_사원마스터` | OG 사원 마스터 |
| `OgEmployeeStoreChangeHistory` | `OG_사원점포변경이력` | OG 사원 점포 변경 이력 |
| `OgStoreChangeHistory` | `OG_점포변경이력` | OG 점포 변경 이력 |
| `OgBRANCHTEAMGROUP` | `OG_BRANCH_TEAMGROUP` | 지사 팀 그룹 |
| `OgBRANCHCLASSEval` | `OG_BRANCHCLASS_EVAL` | 지사 등급 평가 |
| `OgDEPTCLASS` | `OG_DEPTCLASS` | 부서 등급 |
| `OgOFFICEMACHINE` | `OG_OFFICE_MACHINE` | 사무 기기 |
| `OgOFFICERENTAL` | `OG_OFFICE_RENTAL` | 사무실 임대 |
| `OgCOMPANYHISTORY` | `OG_COMPANY_HISTORY` | 회사 연혁 |
| `OrganizationSubBranchGSApplication` | `조직_지점개설신청` | 지점 개설 신청 |

### 프로모션

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `PromotionWApplicationManagement` | `Promotion_w_신청관리` | 프로모션 W 신청 관리 |
| `PromotionWContractSummary` | `Promotion_w_계약집계` | 프로모션 W 계약 집계 |
| `PromotionWPGStatus2` | `Promotion_w_평가현황` | 프로모션 W 평가 현황 |
| `PromotionMMCManagement` | `Promotion_MMC_관리` | MMC 프로모션 관리 |
| `PromotionMMCPOINTStandard` | `Promotion_MMC_Point기준` | MMC 포인트 기준 |
| `PromotionMDRTManagement` | `Promotion_MDRT_관리` | MDRT 프로모션 관리 |
| `PromotionMDRTSJStandard` | `Promotion_MDRT_성적기준` | MDRT 성적 기준 |

---

## module-3-contract (계약관리, 433개)

계약 마스터, 수금, 유지율, 배서, 자동차계약 수수료 등

### 계약 마스터 (핵심)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ContractMasterInsured` | `계약_마스터_피보험자` | **UI: 계약현황** - 피보험자 정보 (성명, 주민번호, 연락처 등) |
| `ContractMasterAutoDetail` | `계약_마스터_자동차_상세` | 계약 마스터 자동차 상세 |
| `ContractMasterEndorsement` | `계약_마스터_배서` | **UI: 배서내역** - 계약 변경/수정 내역 |
| `ContractMasterMaintenanceDetail` | `계약_마스터_유지상세` | 유지 상세 정보 |
| `ContractMasterInsuranceTypeMaintenanceDetail` | `계약_마스터_보종_유지상세` | 보종별 유지 상세 |
| `ContractMasterStatusChangeHistory` | `계약_마스터_상태변경_이력` | **UI: 상태이력** - 계약 상태 변경 이력 |
| `ContractMasterCollectionTransferHistory` | `계약_마스터_수금이전_이력` | 수금 이전 이력 |
| `ContractMasterCollectionTransferHistoryGa` | `계약_마스터_수금이전_이력_가맹` | 가맹 수금 이전 이력 |
| `ContractMasterPrivacyConsentHistory` | `계약_마스터_개인정보동의_이력` | 개인정보 동의 이력 |
| `ContractMasterGASContractUpload` | `계약_마스터_가맹신계약_업로드` | 가맹 신계약 업로드 |
| `ContractMasterOGO` | `계약마스터_이관용` | 계약 마스터 이관용 |

### 계약 상태/이력

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ContractStatusHistory` | `계약_상태이력` | 계약 상태 이력 |
| `ContractStatusHistoryGa` | `계약_상태이력_가맹` | 가맹점 계약 상태 이력 |
| `ContractContractStatusGManagement` | `계약_계약상태_g관리` | 계약 상태 G 관리 |
| `ContractContractStatusUpload` | `계약_계약상태_업로드` | 계약 상태 업로드 |
| `ContractBHMaster` | `계약_배서마스터` | 배서 마스터 |
| `ContractEndorsementManagement` | `계약_배서관리` | 배서 관리 |

### 수금 관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `CollectionInfo` | `수금정보` | **UI: 수금계약** - 수금(보험료 납입) 정보 |
| `CollectionNumberManagement` | `수금번호관리` | **UI: 수금번호관리** - 실적월별 수금번호 관리 |
| `CollectionNumberManagementException` | `수금번호관리_예외` | 수금번호 예외 관리 |
| `CollectionNumberManagementNew` | `수금번호관리_신규` | 수금번호 신규 관리 |
| `CollectionNumberManagement2` | `수금번호관리2` | 수금번호 관리 (v2) |
| `CollectionNumberManagementHistory` | `수금번호관리_이력` | 수금번호 관리 이력 |

### 유지율 관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ContractMaintenanceRate01BaseData` | `계약_유지율01_기초자료` | 유지율 기초 자료 |
| `ContractMaintenanceRate02InsuranceCompanyItemBy` | `계약_유지율02_보험사항목별` | 유지율 보험사 항목별 |
| `ContractMaintenanceRate03InsuranceCompanyBy` | `계약_유지율03_보험사별` | 유지율 보험사별 |
| `ContractMaintenanceRateInsuranceCompanyBy` | `계약_유지율_보험사별` | 유지율 보험사별 (집계) |
| `ContractMaintenanceRateInsuranceCompanyItemBy` | `계약_유지율_보험사항목별` | 유지율 보험사 항목별 (집계) |
| `ContractMaintenanceRateInsuranceCompanyItemByDetail` | `계약_유지율_보험사항목별_상세` | 유지율 보험사 항목별 상세 |
| `ContractMaintenanceRateTypeByContractGG` | `계약_유지율_구분별_고액` | 유지율 구분별 고액 계약 |

### 신계약/유지계약

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ContractSContractJBGHS` | `계약_신계약종합_성과` | 신계약 종합 성과 |
| `ContractSContractJBGSPattern` | `계약_신계약종합_패턴` | 신계약 종합 패턴 |
| `ContractRetentionContractSJManagement` | `계약_유지계약_성적관리` | 유지 계약 성적 관리 |
| `ContractRetentionContractUpload` | `계약_유지계약_업로드` | 유지 계약 업로드 |
| `ContractGSContractSNameS` | `계약_관심신계약_생명` | 관심 신계약 (생명) |

### 계약 업로드/패턴

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ContractUploadOS` | `계약_업로드_옵션` | 계약 업로드 옵션 |
| `ContractUploadProcessingOS` | `계약_업로드_처리옵션` | 계약 업로드 처리 옵션 |
| `ContractUploadExtractionPattern` | `계약_업로드_추출패턴` | 계약 업로드 추출 패턴 |
| `ContractDOTUploadStatus2` | `계약_동일계약자_업로드_현황` | **UI: 데이터업로드현황** - 메가넷 데이터 업로드 현황 |
| `ContractItemByUpload` | `계약_항목별_업로드` | 항목별 업로드 |

### 자동차 계약 수수료 (보험사별)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ContractAutoCommissionDBHJ` | `계약_자동차수수료_동부화재` | 동부화재 자동차 수수료 |
| `ContractAutoCommissionLotteNonLife` | `계약_자동차수수료_롯데손해` | 롯데손해 자동차 수수료 |
| `ContractAutoCommissionMeritzFire` | `계약_자동차수수료_메리츠화재` | 메리츠화재 자동차 수수료 |
| `ContractAutoCommissionHanwhaNonLife` | `계약_자동차수수료_한화손해` | 한화손해 자동차 수수료 |
| `ContractAutoCommissionHyundaiMarine` | `계약_자동차수수료_현대해상` | 현대해상 자동차 수수료 |
| `ContractAutoCommissionHeungkukFire` | `계약_자동차수수료_흥국화재` | 흥국화재 자동차 수수료 |
| `ContractAutoCommissionKbNonLife` | `계약_자동차수수료_KB손해` | KB손해 자동차 수수료 |

### 자동차 신계약 (보험사별)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ContractAutoSContractDBHJ` | `계약_자동차신계약_동부화재` | 동부화재 자동차 신계약 |
| `ContractAutoSContractLotteNonLife` | `계약_자동차신계약_롯데손해` | 롯데손해 자동차 신계약 |
| `ContractAutoSContractMeritzFire` | `계약_자동차신계약_메리츠화재` | 메리츠화재 자동차 신계약 |
| `ContractAutoSContractHanwhaNonLife` | `계약_자동차신계약_한화손해` | 한화손해 자동차 신계약 |
| `ContractAutoSContractHeungkukFire` | `계약_자동차신계약_흥국화재` | 흥국화재 자동차 신계약 |
| `ContractAutoSContractKbNonLife` | `계약_자동차신계약_KB손해` | KB손해 자동차 신계약 |

### 기타 계약

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ContractPrivacyInfoConsentS` | `계약_개인정보동의` | 개인정보 동의 |
| `ContractPrivacyInfoConsentPolicyNumber2` | `계약_개인정보동의_증권` | 증권별 개인정보 동의 |
| `ContractNOBBCodeManagement` | `계약_내무인_코드관리` | 내무인 코드 관리 |
| `ContractRKSJJClosing` | `계약_랭킹성적재마감` | 랭킹 성적 재마감 |
| `ContractImperfectSalesPerCaseDetail2` | `계약_불완전판매_건별상세` | 불완전판매 건별 상세 |
| `ContractSGMJManagerHistory` | `계약_설계사모집자관리_이력` | 설계사 모집자 관리 이력 |
| `ContractOGChangeHistory` | `계약_이관_변경이력` | 계약 이관 변경 이력 |
| `ContractOBContractUpload` | `계약_입보계약_업로드` | 입보 계약 업로드 |
| `ContractJGRetentionContractUpload` | `계약_자기유지계약_업로드` | 자기 유지 계약 업로드 |
| `ContractJGSContractUpload` | `계약_자기신계약_업로드` | 자기 신계약 업로드 |
| `ContractChOS` | `계약_추가옵션` | 계약 추가 옵션 |

### CP/CR 계약 이력

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `CpCONTRACTCONTINURATEHisV3` | `CP_CONTRACT_CONTINURATE_HIS_V3` | 계약 지속율 이력 (V3) |
| `CpDAILYCOLLECTHis` | `CP_DAILY_COLLECT_HIS` | 일별 수금 이력 |
| `CpFINALCOLLECTROWDATA` | `CP_FINAL_COLLECT_ROWDATA` | 최종 수금 원시 데이터 |
| `CpMainINSURANCE` | `CP_MAIN_INSURANCE` | 주보험 |
| `CpMONTHCOLLECTHis` | `CP_MONTH_COLLECT_HIS` | 월별 수금 이력 |
| `CrCONTRACTHISTORY` | `CR_CONTRACT_HISTORY` | 계약 이력 |
| `CrCONTRACTSTATUSHis` | `CR_CONTRACT_STATUS_HIS` | 계약 상태 이력 |
| `CrNEWCONTRACTTRANSHis` | `CR_NEW_CONTRACT_TRANS_HIS` | 신계약 이전 이력 |

---

## module-5-commission (수수료/마감, 421개)

수수료 계산, 마감 처리, 지급 규정, 누적/환수 관리

### 마감 마스터

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ClosingMaster` | `마감_마스터` | **핵심** - 월별 마감 마스터 |
| `ClosingMasterMT` | `마감_마스터_MT` | 마감 마스터 MT |
| `ClosingMasterChangeHistory` | `마감_마스터_변경이력` | 마감 마스터 변경 이력 |
| `ClosingMasterDetailItem` | `마감_마스터_상세항목` | 마감 상세 항목 |
| `ClosingMasterDetailItemHistory` | `마감_마스터_상세항목_이력` | 마감 상세 항목 이력 |
| `ClosingMasterHr` | `마감_마스터_인사` | 마감 인사 정보 |
| `ClosingMasterJoinApplication` | `마감_마스터_입사신청` | 마감 입사 신청 |
| `ClosingMasterBankbook` | `마감_마스터_통장` | 마감 통장 정보 |

### 수수료 집계/상세

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `CommissionSummaryEmployee` | `수수료_집계_사원` | **UI: 수수료집계** - 사원별 월 수수료 집계 (신계약, 유지, 세금, 지급액) |
| `CommissionSummaryEmployeeMegaRich` | `수수료_집계_사원_메가_리치` | 메가 리치 수수료 집계 |
| `CommissionSummaryEmployeeMegaF` | `수수료_집계_사원_메가에프` | 메가에프 수수료 집계 |
| `CommissionSummaryEmployeeMegaFVFC` | `수수료_집계_사원_메가에프_VFC` | 메가에프 VFC 수수료 집계 |
| `CommissionDetailEmployee` | `수수료_상세_사원` | **UI: 지급내역기준** - 사원별 수수료 상세 (건별 수수료율, 금액) |
| `CommissionDetailEmployeeMegaRich` | `수수료_상세_사원_메가_리치` | 메가 리치 수수료 상세 |
| `CommissionDetailEmployeeMegaF` | `수수료_상세_사원_메가에프` | 메가에프 수수료 상세 |
| `CommissionDetailEmployeeConversion` | `수수료_상세_사원_정산` | 수수료 상세 정산 |
| `CommissionDetailEmployeeException` | `수수료_상세_사원_예외` | 수수료 상세 예외 |

### 수수료 누적/등급

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `CommissionAccumulation` | `수수료_누적` | **UI: 적립금관리** - 수수료 누적(적립금) |
| `CommissionAccumulationMegaF` | `수수료_누적_메가에프` | 메가에프 수수료 누적 |
| `CommissionDG` | `수수료_등급` | 수수료 등급 |
| `CommissionClosing` | `수수료_마감` | 수수료 마감 |

### 수수료 규정/지급 기준

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ManagerCommissionPaymentStandard` | `관리자_수수료_지급기준` | 관리자 수수료 지급 기준 |
| `ManagerCommissionRule` | `관리자_수수료_규정` | 관리자 수수료 규정 |
| `CommissionPaymentRuleRich` | `수수료_지급_규정_리치` | 리치 수수료 지급 규정 |
| `CommissionPaymentRuleMegaF` | `수수료_지급_규정_메가에프` | 메가에프 수수료 지급 규정 |
| `CommissionConversionRule` | `수수료_정산_규정` | 수수료 정산 규정 |
| `CommissionRefundRule2` | `수수료_환수_규정2` | 수수료 환수 규정 |
| `MaintenanceCommissionRule` | `유지_수수료_규정` | 유지 수수료 규정 |
| `MaintenanceCommissionRulePaymentRate` | `유지_수수료_규정_지급율` | 유지 수수료 지급율 |
| `PerformanceCommissionRule` | `성과_수수료_규정` | 성과 수수료 규정 |
| `CommissionExtractionPattern` | `수수료_추출_패턴` | 수수료 추출 패턴 |

### 미환수 관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `UnrecoveredMaster` | `미환수_마스터` | **UI: 미환수관리** - 미환수(미회수) 수수료 마스터 |
| `UnrecoveredMasterMega` | `미환수_마스터_메가` | 메가 미환수 마스터 |
| `UnrecoveredMasterMegaF` | `미환수_마스터_메가에프` | 메가에프 미환수 마스터 |
| `UnrecoveredMasterBranch` | `미환수_마스터_지점` | 지점별 미환수 마스터 |

### 수수료 계약 업로드 (브랜드/옵션별)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `CommissionContractUpload` | `수수료_계약_업로드` | 수수료 계약 업로드 (기본) |
| `CommissionContractUploadMegaRich` | `수수료_계약_업로드_메가_리치` | 메가 리치 업로드 |
| `CommissionContractUploadMegaF` | `수수료_계약_업로드_메가에프` | 메가에프 업로드 |
| `CommissionContractUploadMegaBR` | `수수료_계약_업로드_메가_블루` | 메가 블루 업로드 |
| `CommissionContractUploadMegaBS` | `수수료_계약_업로드_메가_보수` | 메가 보수 업로드 |
| `CommissionContractUploadMegaSRM` | `수수료_계약_업로드_메가_SRM` | 메가 SRM 업로드 |

> **참고**: 수수료 계약 업로드는 브랜드(메가/리치/메가에프/블루 등)와 옵션 조합별로 30개 이상의 엔티티가 존재합니다.

### 수수료 조직/지점

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `CommissionOrganizationRich` | `수수료_조직_리치` | 리치 조직별 수수료 |
| `CommissionOrganizationMegaF` | `수수료_조직_메가에프` | 메가에프 조직별 수수료 |
| `CommissionPaymentBranchSummary` | `수수료_지급_지점_집계` | 지점별 수수료 지급 집계 |
| `CommissionBranchByChG` | `수수료_지점_추가` | 지점 추가 수수료 |
| `CommissionShareHolder` | `수수료_주식보유자` | 주식 보유자 수수료 |

### 리치/메가에프 마감

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `RichClosingMaster` | `리치_마감_마스터` | 리치 마감 마스터 |
| `RichInsuranceCompanyByPaymentStandard` | `리치_보험사별_지급기준` | 리치 보험사별 지급 기준 |
| `MegaFClosingMaster` | `메가에프_마감_마스터` | 메가에프 마감 마스터 |
| `MegaFInsuranceCompanyByPaymentStandard` | `메가에프_보험사별_지급기준` | 메가에프 보험사별 지급 기준 |

### 리포트

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ReportSContract6GODOT` | `리포트_신계약_6개월_동적` | 신계약 6개월 동적 리포트 |
| `ReportStoreChO6GODOT` | `리포트_점포_출근_6개월_동적` | 점포 출근 6개월 동적 리포트 |

---

## module-6-accounting (경리/회계, 87개)

경리, 손익, 보험료 정산, 임직원 급여, 이체, 보증보험 등

### 외부채권/압류

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `AccountingExternalBondSeizureManagement` | `경리_외부채권압류관리` | **UI: 보류자관리** - 외부 채권 압류(보류) 관리 |
| `AccountingExternalBondSeizureManagementDetail` | `경리_외부채권압류관리_상세` | 압류 관리 상세 |

### 지사 손익

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `BranchProfitLossProfitLoss2` | `지사손익_손익` | **UI: 사업단손익** - 지사 손익 |
| `BranchProfitLossCommission` | `지사손익_수수료` | 지사 손익 - 수수료 부문 |
| `BranchProfitLossSCh` | `지사손익_시책` | 지사 손익 - 시책(인센티브) 부문 |

### 지사 공제

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `BranchDeductionGBDeductionDetail2` | `지사공제_기본공제내역` | 지사 기본 공제 내역 |
| `BranchDeductionEtcDeductionItemManagement` | `지사공제_기타공제_항목관리` | 기타 공제 항목 관리 |
| `BranchDeductionEtcDeduction2` | `지사공제_기타공제2` | 기타 공제 2 |
| `BranchDeductionAdvancePaymentRegistration` | `지사공제_선지급등록` | 선지급 등록 |

### 위험충당금

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `OHOChJBG` | `위험예치준비금` | 위험 예치 준비금 |
| `OHChDGAdvancePayment` | `위험충당금선지급` | 위험충당금 선지급 |
| `OHChDGBH` | `위험충당금반환` | 위험충당금 반환 |
| `OHChDGHG` | `위험충당금환급` | 위험충당금 환급 |

### 시재표

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `CashStatementEtcTransactionDetail2` | `시재표_기타거래내역` | 시재표 기타 거래 내역 |
| `CashStatementDGSOO` | `시재표_당기순이익` | 시재표 당기 순이익 |
| `CashStatementBankTransactionDetail2` | `시재표_은행거래내역` | 시재표 은행 거래 내역 |

### BR (지사/사업단 회계)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `BrBRANCHCARPREMIUMACCOUNT` | `BR_BRANCH_CARPREMIUM_ACCOUNT` | **UI: 자동차보험료정산** - 지사 자동차 보험료 계정 |
| `BrBRANCHLONGPREMIUMACCOUNT` | `BR_BRANCH_LONGPREMIUM_ACCOUNT` | **UI: 장기보험료정산** - 지사 장기 보험료 계정 |
| `BrBRANCHDEDUCT` | `BR_BRANCH_DEDUCT` | **UI: 지사공제** - 지사 공제 |
| `BrBRANCHDEDUCTACCOUNT` | `BR_BRANCH_DEDUCT_ACCOUNT` | 지사 공제 계정 |
| `BrBRANCHPROMOTIONACCOUNT` | `BR_BRANCH_PROMOTION_ACCOUNT` | 지사 프로모션 계정 |
| `BrBRANCHYearBIZRESULT` | `BR_BRANCH_YEAR_BIZRESULT` | **UI: 연간사업실적** - 연간 사업 실적 |
| `BrDIVISIONDEDUCTACCOUNT` | `BR_DIVISION_DEDUCT_ACCOUNT` | **UI: 사업단공제정산** - 사업단 공제 계정 |
| `BrDIVISIONPREMIUMACCOUNT` | `BR_DIVISION_PREMIUM_ACCOUNT` | **UI: 사업단보험료정산** - 사업단 보험료 계정 |
| `BrROWDATAUPLOADSTATUS` | `BR_ROWDATAUPLOAD_STATUS` | 원시 데이터 업로드 상태 |
| `BrCHARGEINSURANCE` | `BR_CHARGE_INSURANCE` | 담보 보험 |

### 배당/분배

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `BrDIVIEDPAYCLOSE` | `BR_DIVIEDPAY_CLOSE` | 배당금 지급 마감 |
| `BrDIVIEDPAYHISTORY` | `BR_DIVIEDPAY_HISTORY` | 배당금 지급 이력 |
| `BrDIVIEDPAYTOTALAMOUNT` | `BR_DIVIEDPAY_TOTALAMOUNT` | 배당금 총액 |

### 보증보험

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `BrGUARANTEESHORTS` | `BR_GUARANTEE_SHORTS` | 보증보험 부족분 |
| `BrGUARANTEESHORTSBRANCH` | `BR_GUARANTEE_SHORTS_BRANCH` | 지사별 보증보험 부족분 |
| `BrEFFECTIVEGUARANTEE` | `BR_EFFECTIVE_GUARANTEE` | 유효 보증 |

### FI (경리/재무)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `FiBankSTATEMENT` | `FI_BANK_STATEMENT` | 은행 거래내역 |
| `FiBANKBOOKBALANCE` | `FI_BANKBOOK_BALANCE` | 통장 잔고 |
| `FiTRANSFERCLOSE` | `FI_TRANSFER_CLOSE` | **UI: FC계좌이체마감** - 이체 마감 |
| `FiFPPREMIUMTRANSFER` | `FI_FPPREMIUM_TRANSFER` | FP 보험료 이체 |
| `FiEMPLOYEESALARYPay` | `FI_EMPLOYEE_SALARY_PAY` | 임직원 급여 지급 |
| `FiEMPLOYEESALARYCLOSE` | `FI_EMPLOYEE_SALARY_CLOSE` | 급여 마감 |
| `FiEXPENSECLOSE` | `FI_EXPENSE_CLOSE` | 경비 마감 |
| `FiRETURNTax` | `FI_RETURN_TAX` | 반환세 |
| `FiWITHHOLDINGCLOSE` | `FI_WITHHOLDING_CLOSE` | 원천징수 마감 |
| `FiRISKALLOWANCESPREPAY` | `FI_RISKALLOWANCES_PREPAY` | 위험충당금 선지급 |
| `FiRISKALLOWANCESRETURN` | `FI_RISKALLOWANCES_RETURN` | 위험충당금 반환 |

### 확정신고

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `HJDeclarationGSS` | `확정신고_계산서` | 확정신고 계산서 |
| `HJDeclarationTaxGSS` | `확정신고_세금계산서` | 확정신고 세금 계산서 |

### FP 보증/보험료

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `FpLONGPREMIUMACCOUNT` | `FP_LONGPREMIUM_ACCOUNT` | FP 장기 보험료 계정 |
| `FpSURETYINSEval` | `FP_SURETYINS_EVAL` | FP 보증보험 평가 |
| `FpSURETYINSSUBSCRIP` | `FP_SURETYINS_SUBSCRIP` | FP 보증보험 가입 |

---

## module-7-compliance (준법감시/리스크, 68개)

리스크 모니터링, 민원, 불완전판매, 교육이수, 제재, RMS 등

### 민원 관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `RiskComplaintManagement` | `리스크_민원관리` | **UI: 민원관리** - 내부 민원/이슈 관리 |
| `RiskInsuranceCompanyComplaint` | `리스크_보험사민원` | 보험사 민원 |
| `RiskInsuranceCompanyVOCComplaint` | `리스크_보험사VOC민원` | **UI: 보험사VOC민원** - 보험사 VOC(고객의 소리) |
| `RiskFPComplaint` | `리스크_FP민원` | FP 민원 |
| `RiskVOCComplaint` | `리스크_VOC민원` | VOC 민원 |

### 불완전판매

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `RiskImperfectSales` | `리스크_불완전판매` | **UI: 불완전판매관리** - 불완전판매 기록 |
| `FsIMPERFECTSALES` | `FS_IMPERFECT_SALES` | 불완전판매 (FS 시스템) |
| `FsIMPERFECTSALESROWDATA` | `FS_IMPERFECT_SALES_ROWDATA` | 불완전판매 원시 데이터 |

### 교육/이수

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `ComplianceEducationCourseManagement` | `준법_교육과정관리` | **UI: 교육과정이수현황** - 준법 교육 과정 관리 |
| `ComplianceEducationCourseCompletionJ` | `준법_교육과정이수자` | 교육 과정 이수자 |
| `RiskEducationCourseCompletionStatus2Master` | `리스크_교육과정이수현황_마스터` | 교육 이수 현황 마스터 |
| `RiskEducationCourseCompletionStatus2Detail` | `리스크_교육과정이수현황_상세` | 교육 이수 현황 상세 |
| `RiskOJSalesEducationDSJ` | `리스크_완전판매교육대상자` | 완전판매 교육 대상자 |

### 리스크 모니터링

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `RiskGOContractMMaintenance` | `리스크_고액계약미유지` | **UI: 고액계약미유지** - 고액 계약 미유지 모니터링 |
| `RiskDOContractJGBData` | `리스크_동일계약자_기본자료` | **UI: 동일계약분산계약** - 동일 계약자 기본 자료 |
| `RiskDOContractJStatistics` | `리스크_동일계약자_통계` | 동일 계약자 통계 |
| `RiskJGContract` | `리스크_자기계약` | **UI: 자기계약** - 자기 계약 모니터링 |
| `RiskJGContractDetail` | `리스크_자기계약_상세` | 자기 계약 상세 |
| `RiskJGContractMaster` | `리스크_자기계약_마스터` | 자기 계약 마스터 |
| `RiskBGD` | `리스크_비가동` | **UI: 비가동자** - 비활동 설계사 모니터링 |
| `RiskOMOChJJContract` | `리스크_월말월초집중계약` | **UI: 월말월초집중계약** - 월말/월초 집중 계약 모니터링 |
| `RiskContractDGSGSCurrentMonth` | `리스크_계약다건설계사_당월` | 다건 계약 설계사 (당월) |
| `RiskJSDGSGS` | `리스크_종신다건설계사` | 종신 다건 설계사 |
| `RiskGSContract` | `리스크_관심계약` | 관심 계약 |
| `RiskOSOOJ` | `리스크_인사유의자` | 인사 유의자 |
| `RiskMMaintenanceDetail` | `리스크_미유지상세` | 미유지 상세 |
| `RiskMJJSGJSO` | `리스크_모집자수금자상이` | 모집자-수금자 상이 |
| `RiskOChRate` | `리스크_연체율` | 연체율 |
| `RiskGSAccountSGStatus2` | `리스크_가상계좌수금현황` | 가상계좌 수금 현황 |

### 제재 관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `RiskSanctionHistoryTOB` | `리스크_제재이력테이블` | **UI: 제재현황** - 제재 이력 |
| `RiskGGSanctionRegistrationManagement` | `리스크_기관제재등록관리` | 기관 제재 등록 관리 |
| `RiskSanctionReviewDSJ` | `RISK_제재심의대상자` | 제재 심의 대상자 |
| `RiskSanctionReviewOOJ` | `RISK_제재심의위일정` | 제재 심의위 일정 |

### 정기보고서

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `RiskJGReport01DRJStatus2` | `리스크_정기보고서_01_대리점현황` | 정기보고서 - 대리점 현황 |
| `RiskJGReport02CommissionStatus2` | `리스크_정기보고서_02_수수료현황` | 정기보고서 - 수수료 현황 |
| `RiskJGReport03SContractStatus2SB` | `리스크_정기보고서_03_신계약현황_생보` | 정기보고서 - 신계약 현황 (생보) |
| `RiskJGReport04SContractStatus2SB` | `리스크_정기보고서_04_신계약현황_손보` | 정기보고서 - 신계약 현황 (손보) |
| `RiskJGReport05SubBranchByPerformance2` | `리스크_정기보고서_05_지점별실적` | 정기보고서 - 지점별 실적 |
| `RiskJGReport06JChR` | `리스크_정기보고서_06_정착률` | 정기보고서 - 정착률 |
| `RiskJGReport07GDR` | `리스크_정기보고서_07_가동률` | 정기보고서 - 가동률 |

### 정보보호/현장점검

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `RiskInfoBHDDJ` | `리스크_정보보호담당자` | 정보보호 담당자 |
| `RiskInfoBHChKResult` | `리스크_정보보호체크결과` | 정보보호 체크 결과 |
| `RiskInfoBHChKMJ` | `리스크_정보보호체크문장` | 정보보호 체크 문장 |
| `RiskHJJGHistory` | `리스크_현장점검이력` | 현장 점검 이력 |
| `RkVISITPRECHECK` | `RK_VISIT_PRECHECK` | 방문 사전점검 |

### FS (종합분석)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `FsOFFSITESURVEILLANCET01` | `FS_OFFSITE_SURVEILLANCE_T01` | 비현장 감시 T01 |
| `FsOFFSITESURVEILLANCET02` | `FS_OFFSITE_SURVEILLANCE_T02` | 비현장 감시 T02 |
| `FsOFFSITESURVEILLANCET03` | `FS_OFFSITE_SURVEILLANCE_T03` | 비현장 감시 T03 |
| `FsSYNTHESIZEANALYSISV2` | `FS_SYNTHESIZE_ANALYSIS_V2` | 종합 분석 V2 |

### RMS (리스크관리시스템)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `RmsContractMaster` | `RMS_계약마스터` | **UI: RMS결과** - RMS 계약 마스터 |
| `RmsInsuranceCompanyInsuranceTypeByPaymentRate` | `RMS_보험사보종별지급율` | RMS 보험사 보종별 지급율 |
| `RmsEmployeeGuarantee` | `RMS_사원보증` | RMS 사원 보증 |
| `RmsSChResult` | `RMS_산출결과` | RMS 산출 결과 |
| `RmsRiskManagement` | `RMS_리스크관리` | RMS 리스크 관리 |

---

## module-8-auto (자동차보험, 14개)

자동차보험 계약, 비교견적, 배서, 수납

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `AutoContractMaster` | `자동차_계약마스터` | **UI: 자동차계약현황** - 자동차 보험 계약 마스터 (차량, 보장, 보험료) |
| `AutoEndorsement` | `자동차_배서` | **UI: 자동차배서** - 자동차 계약 변경/배서 |
| `AutoCollection` | `자동차_수납` | 자동차 보험료 수납 |
| `AutoChBMaster` | `자동차_채번마스터` | 자동차 채번 마스터 |
| `AutoDG` | `자동차등급` | 자동차 등급 |
| `AutoChGBSP` | `자동차_추가부속품` | 자동차 추가 부속품 |
| `AutoTByORate` | `자동차_특별요율` | 자동차 특별 요율 |
| `AutoBGGJ` | `자동차비교견적` | **UI: 비교견적등록/현황** - 자동차 비교견적 |
| `AutoBGGJApplication` | `자동차_비교견적_신청` | 비교견적 신청 |
| `AutoBGGJResult` | `자동차비교견적_결과` | 비교견적 결과 |
| `AutoBGGJPrivacyInfo` | `자동차비교견적_개인정보` | 비교견적 개인정보 |
| `AutoBGGJPrivacyInfoPG` | `자동차비교견적_개인정보파기` | 비교견적 개인정보 파기 |
| `AutoBGGJChGBSP` | `자동차비교견적_추가부속품` | 비교견적 추가 부속품 |
| `AutoBGGJTByORate` | `자동차비교견적_특별요율` | 비교견적 특별 요율 |

---

## module-9-system (시스템/문서, 172개)

문서관리, 교육, 고객관리, 지점경비, 소득결산, 회계기록 등

### 문서 관리 (ET)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `EtDOCUMENTCode` | `ET_DOCUMENT_CODE` | 문서 코드 |
| `EtDOCUMENTDRAFT` | `ET_DOCUMENT_DRAFT` | 문서 기안 |
| `EtDOCUMENTRECEIVE` | `ET_DOCUMENT_RECEIVE` | 문서 수신 |
| `EtDOCUMENTSENDING` | `ET_DOCUMENT_SENDING` | 문서 발송 |
| `EtBRANCHDocSENDING` | `ET_BRANCH_DOC_SENDING` | 지사 문서 발송 |

### 교육 관리 (IS)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `IsEducationCourse` | `IS_EDUCATION_COURSE` | 교육 과정 |
| `IsEducationApplication` | `IS_EDUCATION_APPLICATION` | 교육 신청 |
| `IsEDUCATIONMain` | `IS_EDUCATION_MAIN` | 교육 메인 |
| `IsEDUCATIONREQUEST` | `IS_EDUCATION_REQUEST` | 교육 요청 |

### 고객 관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `IsCUSTOMER` | `IS_CUSTOMER` | 고객 마스터 |
| `IsCUSTOMERGROUP` | `IS_CUSTOMER_GROUP` | 고객 그룹 |
| `IsCUSTOMERINGROUP` | `IS_CUSTOMER_INGROUP` | 고객 그룹 소속 |

### 소득/수입 관리

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `IsINCOMECLOSE` | `IS_INCOME_CLOSE` | 소득 마감 |
| `IsINCOMEDETAIL` | `IS_INCOME_DETAIL` | 소득 상세 |
| `IsINCOMEITEMCODE` | `IS_INCOME_ITEM_CODE` | 소득 항목 코드 |
| `IsINCOMERESULT` | `IS_INCOME_RESULT` | 소득 결과 |
| `IsINCOMERESULTFp` | `IS_INCOME_RESULT_FP` | FP별 소득 결과 |
| `IsINCOMERESULTSubBranch` | `IS_INCOME_RESULT_지점` | 지점별 소득 결과 |
| `IsINCOMERESULTTeam` | `IS_INCOME_RESULT_팀` | 팀별 소득 결과 |
| `IsINCOMETOTAL` | `IS_INCOME_TOTAL` | 소득 합계 |

### 지점 경비/지출

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `IsBRANCHEXPENSE` | `IS_BRANCH_EXPENSE` | 지사 경비 |
| `IsBRANCHEXPENSEREQUEST` | `IS_BRANCH_EXPENSE_REQUEST` | 지사 경비 요청 |
| `IsBRANCHPAYINGOUT` | `IS_BRANCH_PAYINGOUT` | 지사 지출 |
| `IsBRANCHSHARE` | `IS_BRANCH_SHARE` | 지사 공유 |

### 계정/보험사

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `IsACCOUNTMASTER` | `IS_ACCOUNT_MASTER` | 계정 마스터 |
| `IsACCCOMPANY` | `IS_ACC_COMPANY` | 회계 회사 |
| `IsACCCOMPANYCLASS` | `IS_ACC_COMPANY_CLASS` | 회계 회사 등급 |
| `IsINSURERBASEINFO` | `IS_INSURER_BASE_INFO` | 보험사 기본 정보 |
| `IsINSURERSALES` | `IS_INSURER_SALES` | 보험사 영업 |
| `IsINSURERSURETYINS` | `IS_INSURER_SURETYINS` | 보험사 보증보험 |

### 수금 리스트 (보험사별)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `IsCOLLECTLIST` | `IS_COLLECT_LIST` | 수금 리스트 (기본) |
| `IsCOLLECTLISTISR101` ~ `ISR119` | `IS_COLLECT_LIST_ISR101` ~ `ISR119` | 보험사별 수금 리스트 (101~119 시리즈) |
| `IsCOLLECTLISTISR202` ~ `ISR212` | `IS_COLLECT_LIST_ISR202` ~ `ISR212` | 보험사별 수금 리스트 (202~212 시리즈) |

### 자동차 계약

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `IsCARCONTRACTHISTORY` | `IS_CARCONTRACT_HISTORY` | 자동차 계약 이력 |
| `IsCARCONTRACTINFOM` | `IS_CARCONTRACT_INFOM` | 자동차 계약 정보 |
| `IsINCOMECARTYPE01` | `IS_INCOME_CAR_TYPE_01` | 자동차 소득 유형 01 |

### 설문/투표

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `IsCRPOLL` | `IS_CRPOLL` | 설문/투표 |
| `IsCRPOLLMAIN` | `IS_CRPOLL_MAIN` | 설문 메인 |
| `IsCRPOLLMYANS` | `IS_CRPOLL_MYANS` | 설문 내 답변 |
| `IsCRPOLLSUB` | `IS_CRPOLL_SUB` | 설문 하위 항목 |

### 경조사/브로슈어

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `IsCONGRATULATIONSCONDOLENCESBLF` | `IS_CONGRATULATIONS_CONDOLENCES_BLF` | 경조사 |
| `IsCONGRATULATIONSCONDOLENCESREQUESTBLF` | `IS_CONGRATULATIONS_CONDOLENCES_REQUEST_BLF` | 경조사 요청 |
| `IsBROCHURE` | `IS_BROCHURE` | 브로슈어 |
| `IsBROCHURECLOSE` | `IS_BROCHURE_CLOSE` | 브로슈어 마감 |

### 시스템 메뉴/대시보드

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `SyMenuMst` | `SY_MENU_MST` | 시스템 메뉴 마스터 |
| `SyChBMaster` | `SY_채번마스터` | 시스템 채번 마스터 |
| `SyDashBoardOOSummaryHSHeadquarters` | `SY_DashBoard_일일집계_회사본부` | 대시보드 일일 집계 (회사/본부) |
| `SyStoreInfoChangeHistoryNEW` | `SY_점포정보변경이력_NEW` | 점포 정보 변경 이력 |
| `SyJJNameD` | `SY_주주명단` | 주주 명단 |

### FP 계정변경/SMS

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `IsFpACCOUNTCHANGE` | `IS_FP_ACCOUNT_CHANGE` | FP 계정 변경 |
| `IsEMPSMS` | `IS_EMP_SMS` | 사원 SMS |
| `IsEMPSMSGROUP` | `IS_EMP_SMS_GROUP` | 사원 SMS 그룹 |

### 회계 기록 (AC)

| Entity 클래스 | 테이블명 | 설명 |
|---|---|---|
| `AcROWRECORDISR100TABLE01` | `AC_ROWRECORD_ISR100_TABLE01` | 회계 원시 기록 테이블 01 |
| `AcROWRECORDISR100TABLE02` | `AC_ROWRECORD_ISR100_TABLE02` | 회계 원시 기록 테이블 02 |

---

## 엔티티 공통 패턴

### 복합 키 (Composite Key)
약 40%의 엔티티가 `@IdClass`를 사용한 복합 키 구조:
- 보험사코드 + 증권번호 + 일련번호
- 실적월 + 사원코드 + 항목코드
- 조직코드 + 기준일자

### 공통 감사(Audit) 필드
대부분의 엔티티에 포함:
- `registerEmployeeCode` (등록자 사원코드)
- `registerDate` (등록일시)
- `modifyEmployeeCode` (수정자 사원코드)
- `modifyDate` (수정일시)

### 네이밍 규칙
- **Entity 접두어**: 모듈별 (`Bo`, `Br`, `Fi`, `Fs`, `Rk`, `Is`, `Og`, `Cp`, `Cr` 등)
- **테이블명**: 한글 사용 (`계약_마스터_피보험자`, `수수료_집계_사원` 등)
- **접미어 패턴**: `OS`(임시), `History/His`(이력), `Detail`(상세), `Master/Mst`(마스터), `Upload`(업로드), `BO`(백업)

### 기술 스택
- **JPA**: Jakarta Persistence API
- **ORM**: Hibernate (Spring Data JPA)
- **Lombok**: `@Getter`, `@NoArgsConstructor`, `@AllArgsConstructor`, `@Builder`
