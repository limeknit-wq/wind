# SQL_ID → Stored Procedure Mapping

SAZ 파일(`fiddler/`, `fiddler_미흡부분/`, `fiddler_필터변경/`)에서 추출한 모든 SQL_ID와 대응하는 저장 프로시저 매핑표.

## 요약

| 항목 | 수 |
|------|-----|
| 총 고유 SQL_ID | **162** |
| SP 확인됨 | **95** |
| 인라인 SQL (SP 없음) | **19** |
| SP 미확인 | **48** |

> **인라인 SQL**: XPLATFORM XML 매퍼에 직접 쿼리가 내장된 항목. DB에 SP 없음.
> 역공학 방법: SAZ 응답의 컬럼 목록으로 테이블 추적 → SP 소스에서 유사 쿼리 참고

## 인사조직

| SQL_ID | SP Name | Blueprint | 프론트 페이지 | SAZ 소스 |
|--------|---------|-----------|-------------|---------|
| `10.metlife/insaorg:AffiliateCompanyFire_s2` | `P_AffiliateCompanyFire_보험사해촉_계약데이터_조회` | Insaorg__AffiliateCompanyFire.md | 4_insurance-app/3_DismissRequest | .../2_보험사해촉신청/인사조직_보험사신청관리_보험사해촉신청_필터_조직메가라이프_신청일자 20220101~20220131.saz |
| `10.metlife/insaorg:BranchCodeApplication_s` | `P_BranchCodeApplication_지점코드신청_상세저장` | Insaorg__BranchCodeApplication.md | 4_insurance-app/5_BranchCodeRequest | .../4_보험사지점코드신청/인사조직_보험사신청관리_보험사지점코드신청_필터_조직메가라이프_신청일자 20220101~20220131.saz |
| `10.metlife/insaorg:BranchM_s` | `P_BranchMemberStatic_점포별재적` | Insaorg__BranchMemnerStatic.md | 3_employee/4_BranchHeadcount | fiddler/1_인사조직/3_사원관리/3_지점별 재적/3_인사조직_인사관리_사원관리_지점별 재적_필터_메가라이프_202201.saz |
| `10.metlife/insaorg:CertificateIssuePgm_NEW_s` | `P_CertificateIssuePgm_증명서발급및신청_조회` | Insaorg__CertificateIssuePgm_NEW.md | 6_certificate/1_CertificateManage | .../0_증명서발급관리/인사조직_증명서발급관리_증명서발급관리_필터_조직메가라이프_신청일자 20220101~20220131.saz |
| `10.metlife/insaorg:CorporateDocuments_s` | `P_CorporateDocuments_법인서류신청_조회` | Insaorg__CorporateDocuments.md | 9_business-support/1_CorpDocRequest | .../0_법인서류신청/인사조직_사업단업무지원_법인서류신청_필터_조직메가라이프_신청일자 20220101~20220131.saz |
| `10.metlife/insaorg:FPBosuEducationRenewal_s` | `P_FPBosuEducationRenewal_보수교육관리_조회` | Insaorg__FPBosuEducationRenewal.md | 3_employee/6_TrainingManage | fiddler/1_인사조직/3_사원관리/7_보수교육관리/7_인사조직_인사관리_사원관리_보수교육관리_필터_메가라이프_씨제이1본부_메가라이프청주.saz |
| `10.metlife/insaorg:FPSuretyInsuranceSeoul_excelcode_s` | `P_FPSuretyInsuranceSelect_재정보증이력조회` | Insaorg__FPSuretyInsurance.md | 7_financial-guarantee/0_SeoulGuarantee | .../0_서울보증보험관리/인사조직_재정보증관리_서울보증보험관리_필터_조직메가라이프_신청일자 20220101~20220131_심사신청.saz |
| `10.metlife/insaorg:FPSuretyInsurance_01_s` | `P_FPSuretyInsuranceSelect_재정보증이력조회` | Insaorg__FPSuretyInsurance.md | 7_financial-guarantee/2_GuaranteeHistory | .../0_서울보증보험관리/인사조직_재정보증관리_서울보증보험관리_필터_조직메가라이프_신청일자 20220101~20220131_심사신청.saz |
| `10.metlife/insaorg:FpNewMember_s` | `P_FpNewMember_입사신청서_조회` | Insaorg__FpNewMember.md | 2_candidate/0_CandidateRegister | fiddler/1_인사조직/2_신청서(후보자)/0_후보자등록/0_인사조직_신청서(후보자)_후보자등록_필터_메가라이프_20220101~20220131.saz |
| `10.metlife/insaorg:FpNewMember_static_2` | `P_FpNewMember_executives_입사신청서_조회` | Insaorg__FpNewMember.md | 2_candidate/0_CandidateRegister | fiddler/1_인사조직/2_신청서(후보자)/0_후보자등록/0_인사조직_신청서(후보자)_후보자등록_필터_메가라이프_20220101~20220131.saz |
| `10.metlife/insaorg:InsuranceRank_s` | `P_통계_보험사실적순위` | Statics__InsuranceRank.md | 보험사별실적순위 | .../1_보험사별 실적순위/통계관리_마감현황(본사DATA)_보험사별실적순위_필터_조직메가라이프_조회년월 202201.saz |
| `10.metlife/insaorg:OrgCmpPgm_Lease_s` | ❓ 미확인 | Insaorg__OrgCmpPgm.md |  | fiddler/1_인사조직/0_조직기본/0_조직(지점코드)관리/0_인사조직_조직(지점코드) 관리_필터_메가라이프.saz |
| `10.metlife/insaorg:PersonnelChange_s2` | `P_PersonnelChange_전출입승인관리_조회` | Insaorg__PersonnelChange.md | 2_candidate/1_RejoinTransfer | .../1_재입사(전출입)신청/1_인사조직_신청서(후보자)_재입사(전출입)신청_필터_메가라이프_20220101~20220131.saz |
| `10.metlife/insaorg:SawonList` | `P_SawonListALL_리스트` | Insaorg__SawonListF.md | 3_employee/3_EmployeeStatus | fiddler/1_인사조직/3_사원관리/2_사원현황조회/2_인사조직_인사관리_사원관리_사원현황조회_필터_메가라이프_20220101~20220131.saz |
| `10.metlife/insaorg:SawonList_All` | ❓ 미확인 |  |  | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `10.metlife/insaorg:SawonRegPgm_03_3` | ❓ 미확인 | Insaorg__SawonRegPgm.md |  | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `10.metlife/insaorg:SawonRegPgm_ComEtc_info` | ❓ 미확인 | Insaorg__SawonRegPgm.md |  | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `10.metlife/insaorg:SawonRegPgm_bosuS_s` | ❓ 미확인 | Insaorg__SawonRegPgm.md |  | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `10.metlife/insaorg:StoreLeaseManagement_s` | `P_StoreLeaseManagement_점포_임대료_마스터_조회` | Insaorg__StoreLeaseManagement.md | 1_branch-asset/0_StoreLeaseManage | .../0_지점임차관리/0_인사조직_지점자산(시설)관리_지점임차관리_필터_메가라이프_20220101~20220131.saz |
| `10.metlife/insaorg:boheomsaOrgMove_dt_s2` | ❓ 미확인 | Insaorg__boheomsaOrgMove.md |  | .../3_보험사소속이동신청/인사조직_보험사신청관리_보험사소속이동신청_필터_조직메가라이프_신청년월 202201~202201.saz |
| `10.metlife/insaorg:boheomsaOrgMove_s2` | `P_boheomsaOrgMove_보험사소속이동_디테일_조회` | Insaorg__boheomsaOrgMove.md | 4_insurance-app/4_TransferRequest | .../3_보험사소속이동신청/인사조직_보험사신청관리_보험사소속이동신청_필터_조직메가라이프_신청년월 202201~202201.saz |
| `10.metlife/insaorg:resignationApplicationPgm_s` | `P_ResignationApplicationPgm_조회` | Insaorg__ResignationApplicationPgm.md | 5_resignation/1_ResignManage | fiddler/1_인사조직/5_퇴사신청관리/0_퇴사신청관리/인사조직_퇴사신청관리_퇴사신청관리_필터_조직메가라이프_퇴사신청일 20220101~20220131.saz |
| `10.metlife/insaorg:resignationApplicationPgm_s_dt` | ❓ 미확인 | Insaorg__ResignationApplicationPgm.md |  | fiddler/1_인사조직/5_퇴사신청관리/0_퇴사신청관리/인사조직_퇴사신청관리_퇴사신청관리_필터_조직메가라이프_퇴사신청일 20220101~20220131.saz |
| `insaorg:AuthChange_01_s` | `P_AuthChange_권한관리` |  | 공통 | fiddler/10_공통/사용자선택_다이얼로그_필터_메가라이프_1명선택시.saz |
| `insaorg:AuthChange_02_s` | `P_AuthChange_권한관리` |  | 3_employee/2_EmployeeInfo | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:EquipmentAdministrationPgm_s` | ❌ 인라인 SQL | Insaorg__EquipmentAdministrationPgm.md |  | .../0_본사(전산,비품)관리/인사조직_직원관리(내근)_본사(전산,비품)관리_필터_구분전체_구분상세본사_구입년월 200101~202604.saz |
| `insaorg:EquipmentSaupdanPgm_s` | ❌ 인라인 SQL | Insaorg__EquipmentSaupdanPgm.md |  | fiddler/1_인사조직/1_지점자산(시설)관리/2_사업단(전산,비품)관리/2_인사조직_지점자산(시설)관리_사업단(전산,비품)관리_필터_메가라이프.saz |
| `insaorg:ExtUpSayoungF_s2` | ❓ 미확인 | Insaorg__ExtUpSayoungF.md |  | fiddler/1_인사조직/4_보험사신청관리/5_FC인사양식/인사조직_보험사신청관리_FC인사양식_필터_생명보험양식교보생명.saz |
| `insaorg:FPCodeList_s` | `P_FPCodeList_FP코드조회` | Insaorg__FPCodeList.md | 3_employee/5_UserCode | fiddler/1_인사조직/3_사원관리/5_사용인코드(보험사)/5_인사조직_인사관리_사원관리_사용인코드(보험사)_필터_메가라이프_씨제이1본부_메가라이프청주.saz |
| `insaorg:FPSuretyInsurance_03_s` | `P_FPSuretyInsuranceSelect_재정보증이력조회_백업_20210315` | Insaorg__FPSuretyInsurance.md | 7_financial-guarantee/2_GuaranteeHistory | fiddler/1_인사조직/7_재정보증관리/1_재정보증이력조회/인사조직_재정보증관리_재정보증이력조회_필터_조직메가라이프_갱신대상 202201.saz |
| `insaorg:InsureCommunicationNetwork_excel` | `P_InsureCommunicationNetwork_보험사담당자_조회` | Insaorg__InsureCommunicationNetwork.md | 0_org-basic/7_DutyContact | .../4_보험사지점코드신청/인사조직_보험사신청관리_보험사지점코드신청_필터_조직메가라이프_신청일자 20220101~20220131.saz |
| `insaorg:OrgCmpList` | ❓ 미확인 | Insaorg__OrgCmpList.md |  | fiddler/1_인사조직/0_조직기본/1_조직현황/1_인사조직_조직현황_필터_메가라이프.saz |
| `insaorg:OrgCmpPgm_HYList` | ❓ 미확인 | Insaorg__OrgCmpPgm.md |  | fiddler/1_인사조직/0_조직기본/5_협회_지점현황/5_인사조직_협회_지점현황_필터_메가라이프.saz |
| `insaorg:OrgCmpPgm_s` | `P_OrgCmpPgm_증명서결재라인` | Insaorg__OrgCmpPgm.md | 0_org-basic/1_OrgManagement | fiddler/1_인사조직/0_조직기본/6_직무담당 연락망/6_인사조직_직무담당 연락망_지점연락망_필터_메가라이프.saz |
| `insaorg:OrgCmpPgm_s1` | `P_OrgCmpPgm_증명서결재라인` | Insaorg__OrgCmpPgm.md | 0_org-basic/7_DutyContact | fiddler/1_인사조직/0_조직기본/6_직무담당 연락망/6_인사조직_직무담당 연락망_사업단연락망_필터_메가라이프.saz |
| `insaorg:OrgInsureJijumF_s` | ❓ 미확인 | Insaorg__OrgInsureJijumF.md |  | .../2_보험사지점코드조회/2_인사조직_조직관리_보험사지점코드 조회_필터_조직메가라이프_보험사교보생명_지점구분지점명_폐쇄여부유지지점.saz |
| `insaorg:OrgInsureJijum_bonsa_s` | ❓ 미확인 | Insaorg__OrgInsureJijum_bonsa.md |  | fiddler/1_인사조직/0_조직기본/3_보험사지점코드관리(본사)/3_인사조직_보험사지점코드관리(본사)_필터_메가라이프.saz |
| `insaorg:OrgRequestPgm_s` | ❓ 미확인 | Insaorg__OrgRequestPgm.md |  | fiddler/1_인사조직/0_조직기본/4_협회_개설,변경,폐점 신청/4_인사조직_협회_개설,변경,폐점 신청_필터_메가라이프_신청자수_2022_01.saz |
| `insaorg:P_FPCodeOrgList_s` | `P_FPCodeOrgList_사업단FP코드조회` | Insaorg__FPCodeOrgList.md | 3_employee/5_UserCode | .../4_사용인코드(사업단)/4_인사조직_인사관리_사원관리_사용인코드_사업단(보험사)_필터_메가라이프_씨제이1본부_메가라이프청주.saz |
| `insaorg:SawonAppointedRequestPgm_detail_s` | `P_SawonAppointedRequestPgm_관리지점_조회` | Insaorg__SawonAppointedRequest.md | 4_insurance-app/2_AppointManage | .../1_위촉신청관리(사업단,본사)/인사조직_보험사신청관리_위족신청관리(사업단,본사)_필터_조직메가라이프_위촉년월 202201~202201.saz |
| `insaorg:SawonAppointedRequestPgm_s` | `P_SawonAppointedRequestPgm_관리지점_조회` | Insaorg__SawonAppointedRequest.md | 4_insurance-app/2_AppointManage | .../1_위촉신청관리(사업단,본사)/인사조직_보험사신청관리_위족신청관리(사업단,본사)_필터_조직메가라이프_위촉년월 202201~202201.saz |
| `insaorg:SawonAppointedRequest_csv_s` | `P_SawonAppointedRequest_사원_위촉관리_마스터_조회` | Insaorg__SawonAppointedRequest.md | 4_insurance-app/1_AppointRequest | .../0_위촉신청(지점)/인사조직_보험사신청관리_위촉신청(지점)_필터_조직_메가라이프_위촉년월_202201~202201_M431854선택시.saz |
| `insaorg:SawonAppointedRequest_detail_s` | `P_SawonAppointedRequest_사원_위촉관리_마스터_조회` | Insaorg__SawonAppointedRequest.md | 4_insurance-app/1_AppointRequest | .../0_위촉신청(지점)/인사조직_보험사신청관리_위촉신청(지점)_필터_조직_메가라이프_위촉년월_202201~202201_M431854선택시.saz |
| `insaorg:SawonAppointedRequest_s` | `P_SawonAppointedRequest_사원_위촉관리_마스터_조회` | Insaorg__SawonAppointedRequest.md | 4_insurance-app/1_AppointRequest | .../0_위촉신청(지점)/인사조직_보험사신청관리_위촉신청(지점)_필터_조직_메가라이프_위촉년월_202201~202201_M431854선택시.saz |
| `insaorg:SawonCertF_code_s` | `P_SawonCertF_증명서발급_직접출력_조회` | Insaorg__SawonCertF.md | 4_insurance-app/6_FCPersonnelForm | fiddler/1_인사조직/4_보험사신청관리/5_FC인사양식/인사조직_보험사신청관리_FC인사양식_필터_생명보험양식교보생명.saz |
| `insaorg:SawonCertF_code_s1` | `P_SawonCertF_증명서발급_직접출력_조회` | Insaorg__SawonCertF.md | 4_insurance-app/6_FCPersonnelForm | fiddler/1_인사조직/4_보험사신청관리/5_FC인사양식/인사조직_보험사신청관리_FC인사양식_필터_생명보험양식교보생명.saz |
| `insaorg:SawonCertF_rdo_S1` | `P_SawonCertF_증명서발급_직접출력_조회` | Insaorg__SawonCertF.md | 4_insurance-app/6_FCPersonnelForm | fiddler/1_인사조직/4_보험사신청관리/5_FC인사양식/인사조직_보험사신청관리_FC인사양식_필터_생명보험양식교보생명.saz |
| `insaorg:SawonCertF_s` | `P_SawonCertF_증명서발급_직접출력_조회` | Insaorg__SawonCertF.md | 4_insurance-app/6_FCPersonnelForm | fiddler/1_인사조직/4_보험사신청관리/5_FC인사양식/인사조직_보험사신청관리_FC인사양식_필터_생명보험양식교보생명.saz |
| `insaorg:SawonFPCodeList_s` | `P_SawonFPCodeList_사용인코드현황_조회` | Insaorg__SawonFPCodeList.md | 3_employee/5_UserCode | fiddler/1_인사조직/3_사원관리/6_사용인코드(사원)/6_인사조직_인사관리_사원관리_사용인코드(사원)_필터_메가라이프_씨제이1본부_메가라이프청주.saz |
| `insaorg:SawonList_p01_s` | `P_SawonListALL_리스트` |  | 공통 사용자검색 팝업 | fiddler/10_공통/사용자선택_다이얼로그_필터_메가라이프_1명선택시.saz |
| `insaorg:SawonRegPgm_01_s` | ❌ 인라인 SQL | Insaorg__SawonRegPgm.md |  | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:SawonRegPgm_02_s` | `P_SawonRegPgm_사원관리요소` | Insaorg__SawonRegPgm.md | 3_employee/1_EmployeeInfoAdmin | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:SawonRegPgm_03_1` | ❓ 미확인 | Insaorg__SawonRegPgm.md |  | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:SawonRegPgm_03_2` | ❓ 미확인 | Insaorg__SawonRegPgm.md |  | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:SawonRegPgm_07_s3` | `P_SawonRegPgm_07_사용인코드_사업단_조회` | Insaorg__SawonRegPgm.md | 3_employee/1_EmployeeInfoAdmin | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:SawonRegPgm_08_s` | `P_SawonRegPgm_사원관리요소` | Insaorg__SawonRegPgm.md | 3_employee/1_EmployeeInfoAdmin | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:SawonRegPgm_10_s` | `P_SawonRegPgm_사원관리요소` | Insaorg__SawonRegPgm.md | 3_employee/1_EmployeeInfoAdmin | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:SawonRegPgm_11_s` | `P_SawonRegPgm_사원관리요소` | Insaorg__SawonRegPgm.md | 3_employee/1_EmployeeInfoAdmin | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:SawonRegPgm_12_s` | ❓ 미확인 | Insaorg__SawonRegPgm.md |  | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:SawonRegPgm_16_s` | ❓ 미확인 | Insaorg__SawonRegPgm.md |  | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:SawonRegPgm_17_s` | ❓ 미확인 | Insaorg__SawonRegPgm.md |  | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:SawonRegPgm_21_s` | ❓ 미확인 | Insaorg__SawonRegPgm.md |  | fiddler/1_인사조직/3_사원관리/1_사원정보/1_인사조직_인사관리_사원관리_사원정보_필터_메가라이프_송병태[대표이사]선택시.saz |
| `insaorg:UsesignetIedgerPgm_s` | `P_사원_사용인감대장_조회` | Insaorg__UsesignetIedgerPgm.md | 9_business-support/2_SealLedger | fiddler/1_인사조직/9_사업단업무지원/1_사용인감대장/인사조직_사업단업무지원_사용인감대장_필터_조직전체_사용일자전체_신청.saz |
| `insaorg:sel_org_combo_mega` | ❓ 미확인 |  |  | fiddler/10_공통/사용자선택_다이얼로그_필터_메가라이프_1명선택시.saz |
| `insaorg:sel_org_combo_mega_test` | ❓ 미확인 |  |  | .../3_수당명세서(사업단)_시점별/수수료_수당명세서_수당명세서(사업단)시점별_필터_조직메가라이프_조회시점반영 202201.saz |
| `insaorg:sel_sawon_tree` | ❓ 미확인 |  |  | .../0_수당명세서(조직)/수수료_수당명세서_수당명세서(조직)_필터_조직메가라이프_업적년월 202201~202201_조직메가라이프.saz |

### 인사조직 — 인라인 SQL 상세

- **`insaorg:EquipmentAdministrationPgm_s`**: 인라인 SQL — 본사(전산,비품) 자산 조회
- **`insaorg:EquipmentSaupdanPgm_s`**: 인라인 SQL — 사업단자산(전산,비품) 관리
- **`insaorg:SawonRegPgm_01_s`**: 인라인 SQL — 사원기본정보 조회 (사원마스터 JOIN)

## 계약관리

### SP 정합성 검증 결과 (2026-05-25)

| 화면 | SP | 주 테이블 | 보조 테이블 | 정합성 | 비고 |
|---|---|---|---|---|---|
| 신계약마감 | 인라인 SQL | 신계약마스터 | SY_마감_사원마스터, SY_마감_점포마스터 | ✅ 완전일치 | NewContractMaster 기반 전환 완료 |
| 계약현황(본사) | P_계약현황_사업단 | 계약마스터, 계약마스터_GA | SY_마감_사원마스터, SY_마감_점포마스터 | ✅ -2~11건(DB동기화) | CM+GA 병렬 UNION |
| 계약현황(조직) | P_계약현황_사업단 | 계약마스터, 계약마스터_GA | SY_마감_사원마스터, SY_마감_점포마스터 | ✅ -2~11건(DB동기화) | 동일 로직 |
| 미유지(연체/실효) | P_OverdueORLapsedContract_미유지_연체실효 | 계약마스터 | SY_마감_사원마스터, SY_마감_점포마스터 | ✅ 로직 일치 | VIEW 조건 Java 재현 |
| 유지율(확정) | P_계약_유지율_01_조회 | 계약_유지율_03_보험사별 | SY_마감_사원마스터, SY_마감_점포마스터, 계약_유지율_구분별계약기간 | ✅ FP+요약행 구현 | 4단계 요약행+낙폭차 |
| 유지율(고액) | P_계약_유지율_01_고액계약_조회 | 계약_유지율_03_보험사별_고액계약 | SY_마감_사원마스터, SY_마감_점포마스터 | ⚠️ 요약행 미구현 | |
| 쉐어현황 | P_쉐어현황_조회 | 수수료공유자 | SY_마감_사원마스터, SY_마감_점포마스터 | ✅ 완전일치 | 10,672건 |
| 확인서출력 | P_보험상품비교설명확인서_조회 | 보험상품비교설명확인서_목록 | SY_마감_사원마스터, SY_마감_점포마스터 | ✅ 완전일치 | NULL contractor 제외+정렬 추가 |
| 수금이관 | P_BcmCollectEscalation_수금이관_조회 | 계약마스터_수금이관이력 | 계약마스터 | ✅ 완전일치 | |

### SQL_ID 매핑

| SQL_ID | SP Name | Blueprint | 프론트 페이지 | SAZ 소스 |
|--------|---------|-----------|-------------|---------|
| `10.metlife/contract:CollectionList_s` | `P_CollectionList_수금리스트` | Contract__CollectionList.md | 0_contract-hq/3_CollectionContract | .../3_수금계약조회/계약관리_계약관리(본사)_수금계약조회_필터_조직메가라이프_최종납입월분 202201_보험사생보교보생명_계약상태전체.saz |
| `10.metlife/contract:ContractKeepRatePer_hs` | `P_계약_유지율_01_고액계약_조회` | Contract__ContractKeepRatePer.md | 0_contract-hq/6_RetentionRateHigh | .../5_유지율(고액)/5_계약관리_계약관리(본사)_유지율(고액)_필터_조직메가라이프_보험사생보_드롭다운교보생명_조회기준FP별_해당월202201.saz |
| `10.metlife/contract:ContractKeepRatePer_s` | `P_계약_유지율_01_조회` | Contract__ContractKeepRatePer.md | 0_contract-hq/5_RetentionRate | .../4_유지율(확정)/4_계약관리_계약관리(본사)_유지율(확정)_필터_조직메가라이프_보험사생보_드롭다운교보생명_조회기준FP별_해당월202201.saz |
| `10.metlife/contract:ContractKeepRatePer_term_s` | `P_계약_유지율_01_조회` | Contract__ContractKeepRatePer.md | 0_contract-hq/5_RetentionRate | .../4_유지율(확정)/4_계약관리_계약관리(본사)_유지율(확정)_필터_조직메가라이프_보험사생보_드롭다운교보생명_조회기준FP별_해당월202201.saz |
| `10.metlife/contract:ContractSimpleJisa_s` | ❓ 미확인 | Contract__ContractSimpleJisa.md |  | .../2_계약간편등록(사업단)/2_계약관리_계약관리(사업단)_계약간편등록(사업단)_필터_조직메가라이프_계약일자20220101~20220131.saz |
| `10.metlife/contract:ShareStatusF_s` | ❓ 미확인 | Contract__ShareStatusF.md |  | fiddler/2_계약관리/1_계약관리(사업단)/3_쉐어현황/3_계약관리_계약관리(사업단)_쉐어현황_필터_조직메가라이프.saz |
| `10.metlife/contract:TranContractFList_01_s` | `P_TranContractFList_수금이관현황_조회` | Contract__TranContractFList.md | 3_collection-transfer/1_CollectionTransfer | .../0_계약관리_수금이관 관리_수금이관 조회_필터_조직메가라이프_이관일자20220101~20220131_이관구분본사Data_조직기준_이관받은사원조직(현)_이관사유전체 |
| `12.yoursasset/contract:ContractRegF_sa_conList_s` | ❓ 미확인 | Contract__ContractRegF_sa.md |  | .../0_계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_보험사생보_드롭다운교보생명_계약구분전체_납입방법전체_계약상태_전체_조회기간20220101~20 |
| `12.yoursasset/contract:ContractRegF_sa_de_s` | ❓ 미확인 | Contract__ContractRegF_sa.md |  | .../0_계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_보험사생보_드롭다운교보생명_계약구분전체_납입방법전체_계약상태_전체_조회기간20220101~20 |
| `12.yoursasset/contract:ContractRegF_sa_de_shareList_s` | ❓ 미확인 | Contract__ContractRegF_sa.md |  | .../0_계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_보험사생보_드롭다운교보생명_계약구분전체_납입방법전체_계약상태_전체_조회기간20220101~20 |
| `12.yoursasset/contract:ContractReg_sa_payListF_s` | ❓ 미확인 |  |  | .../0_계약관리_계약관리(사업단)_계약등록(사업단)_필터_조직메가라이프_보험사생보_드롭다운교보생명_계약구분전체_납입방법전체_계약상태_전체_조회기간20220101~20 |
| `2.mega/P_RiskContractCheckListRank_s` | `P_RiskContractCheckListRank_집중관리계약_순위속보` | Risk__RiskContractCheckListRank.md | 준법/집중관리순위 | .../0_현장점검이력관리/준법감시_점검관리_현장점검이력_현장점검이력관리_필터_조직전체_등록년월 202201~202206_전체.saz |
| `car:CarContractGrpListF_s` | ❓ 미확인 | Car__CarContractGrpListF.md |  | .../1_자동차 계약현황_필터_조직 메가라이프_조회일자202201_설계사,FC_보험사_직접입력.saz |
| `contract:ContracDataListF_GA_s` | ❌ 인라인 SQL |  |  | .../1_계약관리_계약관리(사업단)_계약현황 사업단(조직)_필터_조직메가라이프_보험사생보_드롭다운교보생명_계약구분장기_수납상태전체_계약상태전체_계약일자20220101~ |
| `contract:ContractDataUploadList_s` | ❓ 미확인 | Contract__ContractDataUploadList.md |  | .../7_계약데이터업로드현황/계약관리_계약관리(본사)_계약데이터업로드현황_필터_15일자(2026-05-06 수).saz |
| `contract:ContractItemCompareF_S` | ❌ 인라인 SQL | Contract__ContractItemCompareF.md |  | fiddler/2_계약관리/2_보험상품비교/0_확인서출력/0_계약관리_보험상품비교_확인서출력_필터_조직메가라이프_신청기간20220101~20220131.saz |
| `contract:ContractList_new_s` | ❌ 인라인 SQL | Contract__ContractList.md |  | .../0_신계약 마감조회(전월)/0_계약관리_계약관리(본사)_신계약마감조회(전월)_필터_조직메가라이프_계약일자20220201~20220228.saz |
| `contract:ContractList_s2` | `P_ContractList_보유계약_상세조회` | Contract__ContractList.md | 0_contract-hq/2_ContractStatusHQ | .../2_계약관리_계약관리(본사)_계약현황 본사(조직)_필터_조직메가라이프_수금사원_보험사전체_계약구분장기_계약일자20220101~20220131.saz |
| `contract:OverdueORLapsedContract_s` | `P_OverdueORLapsedContract_미유지_연체실효` | Contract__OverdueORLapsedContract.md | 0_contract-hq/4_OverdueLapsed | .../3_미유지(연체,실효)/3_계약관리_계약관리(본사)_미유지(연체,실효)_필터_조직메가라이프_보험사전체_계약년월202201~202201.saz |
| `pay:PayContractDetailList_STD_NEW_S` | ❌ 인라인 SQL | Pay__PayContractDetailList.md |  | .../수수료_지급수수료_지급수수료정산_수수료건별리스트(표준)수금조직_필터_조직메가라이프_업적년월 202201_보험사생보교보생명.saz |
| `pay:PayContractDetailList_STD_s` | ❌ 인라인 SQL | Pay__PayContractDetailList.md |  | .../4_수수료건별리스트(표준)/수수료_지급수수료_지급수수료정산_수수료건별리스트(표준)_필터_조직메가라이프_업적년월 202201_보험사생보교보생명.saz |
| `risk:ContractImperfectSalesRowData_s` | `P_ContractImperfectSalesRowData_불완전판매_조회` | Risk__ContractImperfectSalesRowData.md | 준법/불완전판매 | .../0_불완전판매관리/준법감시_민원및불완전판매관리_불완전판매관리_불완전판매관리_필터_조직메가라이프_접수일자 20220101~20220630_보험사전체.saz |
| `risk:DispersalContract_s_det` | ❓ 미확인 |  |  | .../3_동일계약자분산계약/준법감시_세일즈모니터링_집중관리_동일계약자분산계약_필터_조직메가라이프_기준년월 202312_진행상태전체.saz |
| `risk:ManyContract_s` | `P_리스크_계약다건설계사_조회` | Risk__ManyContract.md | 준법/계약다건 | .../2_계약다건설계사/준법감시_세일즈모니터링_모니터링_계약다건설계사_필터_조직메가라이프_기준년월 202201_인사유의자전체.saz |
| `risk:ManyContract_s2` | `P_리스크_계약다건설계사_조회` | Risk__ManyContract.md | 준법/계약다건 | .../2_계약다건설계사/준법감시_세일즈모니터링_모니터링_계약다건설계사_필터_조직메가라이프_기준년월 202201_인사유의자전체.saz |
| `risk:MojipSugeumContract_s` | `P_리스크_모집자수금자상이_조회` | Risk__MojipSugeumContract.md | 준법/모집자수금자상이 | .../1_모집자수금자상이/준법감시_세일즈모니터링_모니터링_모집자수금자상이_필터_조직메가라이프_기준년월 202201_보험사생보교보생명.saz |
| `risk:MojipSugeumContract_s2` | `P_리스크_모집자수금자상이_조회` | Risk__MojipSugeumContract.md | 준법/모집자수금자상이 | .../1_모집자수금자상이/준법감시_세일즈모니터링_모니터링_모집자수금자상이_필터_조직메가라이프_기준년월 202201_보험사생보교보생명.saz |
| `risk:MonthCentralContract_list_s` | `P_리스크_월말월초집중계약_조회` | Risk__MonthCentralContract.md | 준법/월말월초집중 | .../0_월말월초집중계약/준법감시_세일즈모니터링_모니터링_월말월초집중계약_필터_조직메가라이프_기준년월 202201_보험사전체.saz |
| `risk:MonthCentralContract_s` | `P_리스크_월말월초집중계약_조회` | Risk__MonthCentralContract.md | 준법/월말월초집중 | .../0_월말월초집중계약/준법감시_세일즈모니터링_모니터링_월말월초집중계약_필터_조직메가라이프_기준년월 202201_보험사전체.saz |

### 계약관리 — 인라인 SQL 상세

- **`contract:ContracDataListF_GA_s`**: 인라인 SQL — GA계약 등록조회
- **`contract:ContractItemCompareF_S`**: 인라인 SQL — 상품비교 확인서 출력
- **`contract:ContractList_new_s`**: 인라인 SQL — 계약현황 조회 (계약마스터+GA UNION)
- **`pay:PayContractDetailList_STD_NEW_S`**: 인라인 SQL — 수수료건별리스트(표준) 수금조직
- **`pay:PayContractDetailList_STD_s`**: 인라인 SQL — 수수료건별리스트(표준) 조회

## 통계관리

| SQL_ID | SP Name | Blueprint | 프론트 페이지 | SAZ 소스 |
|--------|---------|-----------|-------------|---------|
| `10.metlife/statics:Achievement_s` | `P_AchievementInDecrease_업적증감` | Statics__Achievement.md | 2_PerformanceSummary | .../2_업적총괄/통계관리_마감현황(본사DATA)_업적총괄_필터_조직메가라이프_조회기간 220101~220131_보험사생보교보생명.saz |
| `10.metlife/statics:BusinessDay_bonsa_s3` | `P_통계_영업일보_총괄` | Statics__BusinessDay_bonsa_group.md | 1_DailyReport | .../통계관리_마감현황(본사DATA)_영업일보(인별,조직)_필터_조직메가라이프_계약일자 20220101~20220131_보험사생보교보생명.saz |
| `10.metlife/statics:BusinessDay_saeobdan_s3` | `P_통계_영업일보_총괄` | Statics__BusinessDay_saeobdan.md | 1_DailyReport (사업단) | .../0_영업일보(인별,조직)/통계관리_마감현황(사업단DATA)_영업일보(인별,조직)_필터_조직메가라이프_계약일자 220101~220131_보험사생보교보생명.saz |
| `10.metlife/statics:PartialAchievementRank_s` | `P_통계_업적순위` | Statics__Achievement.md | 5_DeptRank | .../5_부문별업적순위/통계관리_마감현황(본사DATA)_부문별업적순위_필터_조직메가라이프_조회기간 220101~220131_보험사생보교보생명.saz |
| `10.metlife/statics:SalesInsuSiljukF_s` | `P_통계_보험사별실적` | Statics__SalesInsuSiljukF.md | 3_InsuranceStatus | .../3_보험사별현황/통계관리_마감현황(본사DATA)_보험사별현황_필터_조직메가라이프_조회기간 220101~220131_보험사생보교보생명.saz |
| `statics:SalesmonthSiljukF_s` | ❌ 인라인 SQL | Statics__SalesmonthSiljukF.md | 4_MonthlyPerformance | .../4_월별업적현황/통계관리_마감현황(본사DATA)_월별업적현황_필터_조직_메가라이프_20220101~20220630.saz |

### 통계관리 — 인라인 SQL 상세

- **`statics:SalesmonthSiljukF_s`**: 인라인 SQL — 월별업적현황 조회

## 수수료

| SQL_ID | SP Name | Blueprint | 프론트 페이지 | SAZ 소스 |
|--------|---------|-----------|-------------|---------|
| `2.mega/pay:PayEtcDeductIncome_MegaNet_s` | ❌ 인라인 SQL | Pay__PayEtcDeductIncome.md |  | .../수수료_예외처리(기타지급,공제)_예외처리(수입_지급)_필터_조직메가라이프_업적년월 202201_보험사전체_구간조회년월 202604~202605.saz |
| `pay:PayBasicCode_s` | ❓ 미확인 |  | 수수료 기본코드 | .../0_이전자금명세서/수수료_수입수수료_수입수수료등록_이전자금명세서_필터_조직메가라이프_업적년월 202201.saz |
| `pay:PayDetailBnsF_STD_S` | ❌ 인라인 SQL | Pay__PayDetailBnsF_STD.md |  | .../2_지급상세내역(표준)/수수료_지급수수료_지급수수료정산_지급상세내역(표준)_필터_조직메가라이프_기간 202201~202201_보험사생보교보생명.saz |
| `pay:PayGrpListF_s2` | 화면별 다른 SP 호출 (Referer 기반 라우팅, 아래 상세 참조) | Pay__PayGrpListF.md |  | .../0_수당명세서(조직)/수수료_수당명세서_수당명세서(조직)_필터_조직메가라이프_업적년월 202201~202201_조직메가라이프.saz |
| `pay:PayGrpListF_yymm_s` | `P_수수료리스트2_시점별` | Pay__PayGrpListF_saupdan_yymm.md |  | .../3_수당명세서(사업단)_시점별/수수료_수당명세서_수당명세서(사업단)시점별_필터_조직메가라이프_조회시점반영 202201.saz |
| `pay:PayJungSanF_s` | ❌ 인라인 SQL | Pay__PayJungSanF.md |  | .../0_이전자금명세서/수수료_수입수수료_수입수수료 등록_이전자금명세서_필터_조직메가라이프_업년년월_201901.saz |
| `pay:PayMasterF_s` | `P_수수료리스트2` (설계사별현황, @조회화면구분=''/'본인') | Pay__PayMasterF.md |  | .../3_설계사별현황/수수료_지급수수료_지급수수료정산_설계사별현황_필터_조직메가라이프_기간 202201~202201.saz |
| `pay:PayRedemptionF_s` | ❌ 인라인 SQL | Pay__PayRedemptionF.md |  | .../1_미환수관리/수수료_지급수수료_적립금,미환수_미환수관리_필터_조직메가라이프_기준일자 20220101.saz |
| `pay:PayRedemptionF_s2` | ❌ 인라인 SQL | Pay__PayRedemptionF.md |  | .../1_미환수관리/수수료_지급수수료_적립금,미환수_미환수관리_필터_조직메가라이프_기준일자 20220101.saz |
| `pay:PaySavingF_s` | ❌ 인라인 SQL | Pay__PaySavingF.md |  | .../0_적립금관리/수수료_지급수수료_적립금,미환수_적립금관리_필터_조직메가라이프_기준일자 20220101.saz |
| `pay:PaySavingF_s2` | ❌ 인라인 SQL | Pay__PaySavingF.md |  | .../0_적립금관리/수수료_지급수수료_적립금,미환수_적립금관리_필터_조직메가라이프_기준일자 20220101.saz |
| `pay:PremiumSaupList_list_s` | ❓ 미확인 | Pay__PremiumSaupList.md | 6_certificate/2_FCIncomeReport | .../1_FC소득신고리스트/인사조직_증명서발급관리_FC소득신고리스트_필터_조직메가라이프_귀속년월 202201~202201.saz |

### 수수료 — Java 구현 매핑

| SP | Java 서비스 | REST Endpoint | 프론트 페이지 | 검증 상태 |
|---|---|---|---|---|
| `P_급여명세서조회` (수당명세서 조직) | `CommissionSummaryEmployeeQdslRepository.searchWithOrgSubquery()` | `GET /v1/commission/summary/allowance` | `5_commission/4_allowance/0_AllowanceOrg.tsx` | ✅ 구현완료 |
| `P_수수료명세서_사원` → `P_수수료명세서_업적_씨제이라이프` (수수료명세서 상세보기) | `AllowanceDetailService.getAllowanceDetail()` | `GET /v1/commission/summary/allowance/detail` | `0_AllowanceOrg.tsx` (AllowanceDetailModal) | ✅ SP 100% 일치 검증완료 (2026-05-27) |
| `P_수수료리스트_본인` (수당명세서 본인) | `CommissionSummaryEmployeeQdslRepository.searchByRange()` | `GET /v1/commission/summary/personal` | `5_commission/4_allowance/2_AllowancePersonal.tsx` | ✅ 구현완료 |
| `P_수수료리스트2` (설계사별현황) | `CommissionSummaryEmployeeQdslRepository.searchWithOrgSubquery()` | `GET /v1/commission/summary` | `5_commission/4_allowance/` | ✅ 구현완료 |
| `P_수수료리스트2_시점별` (수당명세서 사업단 시점별) | `CommissionSummaryEmployeeQdslRepository.searchPointInTime()` | `GET /v1/commission/summary/allowance/point-in-time` | `5_commission/4_allowance/3_AllowancePointInTime.tsx` | ✅ 구현완료 |
| `P_사원지급율등록A_조회` | `PayIncomeEmployeePayRateQdslRepository` | `GET /v1/commission/regulation/employee-pay-rate` | `5_commission/5_rule/` | ✅ 구현완료 |
| `P_사원지급율등록A_등급_조회` | `PayIncomeEmployeePayRateQdslRepository` | `GET /v1/commission/regulation/employee-pay-rate/grades` | `5_commission/5_rule/` | ✅ 구현완료 |

#### `P_수수료명세서_사원` → `P_수수료명세서_업적_씨제이라이프` 상세

- **호출 체인**: `P_수수료명세서_사원` → 본부코드=0000000010(메가라이프) → `P_수수료명세서_업적_씨제이라이프` 분기
- **Java 구현**: `AllowanceDetailService.getAllowanceDetail(performanceMonth, employeeCode)`
- **사용 테이블**: `Pay_지급수수료_수수료상세_사원` (QueryDSL), `수수료집계_사원` (QueryDSL), `SY_마감_사원마스터` (캐시)
- **핵심 로직**:
  - `상품보종` 컬럼: 빈값 → FC 보험사 테이블, `'시상(현금)'` → 기타수수료(시상금)
  - ISR207 자동차 제외 안함 (씨제이라이프 SP는 제외하지 않음 — 표준 SP와 차이)
  - FC/OV/기타 3섹션 + 최종지급액산출(과표, 세금, 미환수, 적립금, 실지급액)
- **검증 결과** (M430018, 202601):
  - FC합계=3,311,869 / OV합계=386,729 / 기타합계=1,977,329 / 실지급액=7,120,587 — SP와 100% 일치

### 수수료 — 인라인 SQL 상세

- **`2.mega/pay:PayEtcDeductIncome_MegaNet_s`**: 인라인 SQL — 예외처리(기타지급,공제) 메가넷 데이터 조회
- **`pay:PayDetailBnsF_STD_S`**: 인라인 SQL — 지급상세내역(표준)
- **`pay:PayGrpListF_s2`**: 동일 SQL_ID를 3개 화면이 공유, XPLATFORM 서버가 Referer(xfdl 경로)로 다른 SP 라우팅:
  - 수당명세서(조직) `PayGrpListF.xfdl` → **`P_급여명세서조회`** (파라미터: 시작지급년월, 종료지급년월, 점포코드, 사원코드, 권한, 구분, 재직여부, 작업자)
  - 수당명세서(본인) `PayPersonListF.xfdl` → **`P_수수료리스트_본인`** (파라미터: 지급시작년월, 지급종료년월, 점포코드, 사원코드, 구분, 권한, 재직여부)
  - 수당명세서(사업단) `PayGrpListF_saupdan.xfdl` → **`P_수수료리스트2`** (파라미터: 시작일자, 종료일자, 사업단코드, 본부코드, 지점코드, 센터코드, 팀코드, 사원코드, 재직구분, 조회사원, 조회화면구분)
- **`pay:PayGrpListF_yymm_s`**: **`P_수수료리스트2_시점별`** — 수당명세서(사업단) 시점별 (파라미터: 시작일자, 종료일자, 사업단코드, 본부코드, 지점코드, 센터코드, 팀코드, 사원코드, 재직구분, 조회사원)
- **`pay:PayJungSanF_s`**: 인라인 SQL — 이전자금명세서 정산 조회
- **`pay:PayMasterF_s`**: **`P_수수료리스트2`** — 설계사별현황 (수수료집계_사원현재조직V_수정 VIEW 사용, 사업단별 분기: 메가라이프→수수료집계_사원현재조직V_수정, 메가리치→수수료집계_사원_메가리치현재조직v, 메가에프→수수료집계_사원_메가에프현재조직v)
- **`pay:PayRedemptionF_s`**: 인라인 SQL — 미환수관리 조회
- **`pay:PayRedemptionF_s2`**: 인라인 SQL — 미환수관리 상세
- **`pay:PaySavingF_s`**: 인라인 SQL — 적립금관리 조회
- **`pay:PaySavingF_s2`**: 인라인 SQL — 적립금관리 상세

## 경리회계

| SQL_ID | SP Name | Blueprint | 프론트 페이지 | SAZ 소스 |
|--------|---------|-----------|-------------|---------|
| `2.mega/account:AccElctrTaxFile_s` | ❓ 미확인 |  |  | .../4_경리회계_사업단 회계_전자(세금)계산서/4_경리회계_사업단 회계_전자(세금)계산서_종이계산서(파일첨부)_필터_업적년월202201_.saz |
| `2.mega/account:AccElctrTaxin_s` | ❓ 미확인 | Account__AccElctrTaxin.md |  | .../4_경리회계_사업단 회계_전자(세금)계산서/4_경리회계_사업단 회계_전자(세금)계산서_사업단 업로드_필터_업적년월202201_.saz |
| `2.mega/account:AccPayBankF_s` | ❌ 인라인 SQL |  |  | .../0_경리회계_입출금관리_FC계좌이체_필터_조직 메가라이프_업적년월202201_퇴직자 제외체크_보류여부 전체.saz |
| `account:AccEtcSijaeMag_s` | ❓ 미확인 | Account__AccEtcSijaeMag.md |  | .../3_경리회계_사업단 회계_시재표(기타)_필터_사업단_전체_결재년월_202201.saz |
| `account:AccProfitMag_s` | ❌ 인라인 SQL | Account__AccProfitMag.md |  | .../5_경리회계_사업단 회계_사업단손익관리_필터_조직 메가라이프_업적년월202201_.saz |
| `account:AccSijaeMag_s` | ❌ 인라인 SQL | Account__AccSijaeMag.md |  | .../2_경리회계_사업단 회계_시재표_통장시재표_필터_조직 메가라이프_업적년월202201_.saz |
| `account:AccSijaeMag_s1` | ❓ 미확인 | Account__AccSijaeMag.md |  | .../0_위촉신청(지점)/인사조직_보험사신청관리_위촉신청(지점)_필터_조직메가라이프_위촉년월 202201~202201.saz |
| `account:PayDeferManage_s` | `P_PayDeferManage_보류자관리_조회` | Account__PayDeferManage.md | 경리/1_보류자관리 | .../1_경리회계_입출금관리_보류자관리_필터_조직 메가라이프_업적년월202201_보류여부 전체.saz |

### 경리회계 — 인라인 SQL 상세

- **`2.mega/account:AccPayBankF_s`**: 인라인 SQL — FC계좌이체(입출금관리) 조회 (mega prefix)
- **`account:AccProfitMag_s`**: 인라인 SQL — 사업단손익관리 조회
- **`account:AccSijaeMag_s`**: 인라인 SQL — 시재표(통장/현금) 조회

## 준법감시

| SQL_ID | SP Name | Blueprint | 프론트 페이지 | SAZ 소스 |
|--------|---------|-----------|-------------|---------|
| `10.metlife/risk:ManyArchitect_s` | ❓ 미확인 |  |  | .../3_자기계약/준법감시_세일즈모니터링_모니터링_자기계약_필터_조직메가라이프_기준년월 202201_전체.saz |
| `10.metlife/risk:VOCHistoryPgm_NEW2_s` | `P_VOCHistoryPgm_VOC보험사민원_조회` | Risk__VOCHistoryPgm_NEW.md | 준법/민원관리_VOC | .../1_보험사민원(VOC)/준법감시_민원및불완전판매관리_민원관리_보험사민원(VOC)_필터_조직메가라이프_접수일자 20220101~20220630_민원현황.saz |
| `2.mega/P_RISK_FPSanctionsHis_s` | `P_FPSanctionsHis_누적제재점수` | Risk__FPSanctionsHis.md | 준법/제재현황_메가 | .../준법감시_제재현황_메가 제재등록관리_필터_조직메가라이프_기준년월 202201_등록일 20220101~20220630_제심위회차년도2022_전체.saz |
| `77.mega_test/sample:RiskDeposResrvDeb_s` | ❌ 인라인 SQL | Pay__RiskDeposResrvDeb.md |  | .../3_위험예치준비금대차(리치)/수수료_지급수수료_적립금,미환수_위험예치준비금대차(리치)_필터_예치시작월 202201.saz |
| `risk:DelinquencyRate_list_s` | `P_리스크_연체율_상세내역` | Risk__DelinquencyRate.md | 준법/연체율상세 | .../5_연체율/준법감시_세일즈모니터링_모니터링_연체율_필터_조직메가라이프_기준년월 202201_보험사전체_조회기준사업단_조직명포함(엑셀다운용).saz |
| `risk:DelinquencyRate_s` | `P_리스크_연체율_조회` | Risk__DelinquencyRate.md | 준법/연체율 | .../5_연체율/준법감시_세일즈모니터링_모니터링_연체율_필터_조직메가라이프_기준년월 202201_보험사전체_조회기준사업단_조직명포함(엑셀다운용).saz |
| `risk:EduCompletionStatus_s` | `P_사원_교육관리_조회` | Risk__EduCompletionStatus.md | 준법/교육이수현황 | .../준법감시_교육운영_교육운영관리_교육과정이수현황_필터_조직_메가라이프_교육등록일_20220101~20221231_교육과정리스트중 제일 상단 자동선택하여 사업단,지점 |
| `risk:FPComplainManagementPgm_s` | ❓ 미확인 | Risk__FPComplainManagementPgm.md |  | .../0_민원관리/준법감시_민원및불완전판매관리_민원관리_민원관리_필터_조직메가라이프_접수일자 전체.saz |
| `risk:JudicialAffairsManagementPgm_s` | ❓ 미확인 | Risk__JudicialAffairsManagementPgm.md |  | fiddler/1_인사조직/7_재정보증관리/2_법원서류관리/인사조직_재정보증관리_법원서류관리_필터_조직메가라이프_접수일자 20220101~20220131.saz |
| `risk:ManyArchitect_list_s` | `P_리스크_자기계약_생성` |  | 준법/자기계약 | .../3_자기계약/준법감시_세일즈모니터링_모니터링_자기계약_필터_조직메가라이프_기준년월 202201_전체.saz |
| `risk:NonOperator_list_s` | `P_리스크_비가동_조회` | Risk__NonOperator.md | 준법/비가동 | .../2_비가동자/준법감시_세일즈모니터링_집중관리_비가동자_필터_조직메가라이프_기준년월 202201_진행상태전체.saz |
| `risk:NonOperator_s` | `P_리스크_비가동_조회` | Risk__NonOperator.md | 준법/비가동 | .../2_비가동자/준법감시_세일즈모니터링_집중관리_비가동자_필터_조직메가라이프_기준년월 202201_진행상태전체.saz |
| `risk:RMSExtantRiskF_s` | `P_RMS_조직별잔존리스크` | Risk__RMSExtantRiskF.md | 준법/RMS_잔존리스크 | fiddler/6_준법감시/7_리스크관리(RMS)/4_조직별잔존리스크/준법감시_리스크관리(RMS)_조직별잔존리스크_필터_산출월 202201.saz |
| `risk:RMSGrpDistF_s` | `P_RMS_리스크관리` | Risk__RMSGrpDistF.md | 준법/RMS_분포 | fiddler/6_준법감시/7_리스크관리(RMS)/3_사업단별분포(월별)/준법감시_리스크관리(RMS)_사업단별분포(월별)_필터_산출월 202201.saz |
| `risk:RMSResultF_code_s` | `P_RMS_결과조회` | Risk__RMSResultF.md | 준법/RMS_결과 | fiddler/6_준법감시/7_리스크관리(RMS)/1_결과조회/준법감시_리스크관리(RMS)_결과조회_필터_조직메가라이프_산출월 202201.saz |
| `risk:RMSResultF_s` | ❌ 인라인 SQL | Risk__RMSResultF.md |  | fiddler/6_준법감시/7_리스크관리(RMS)/1_결과조회/준법감시_리스크관리(RMS)_결과조회_필터_조직메가라이프_산출월 202201.saz |
| `risk:RMSRisk_SetWeightCodeF_s` | `P_RMS_Risk_가중치관리` |  | 준법/RMS_가중치코드 | fiddler/6_준법감시/7_리스크관리(RMS)/2_가중치설정/준법감시_리스크관리(RMS)_가중치설정_필터_구분 RMS생보.saz |
| `risk:RMSRisk_SetWeightF_s` | `P_RMS_가중치설정` | Risk__RMSRisk_SetWeightF.md | 준법/RMS_가중치 | fiddler/6_준법감시/7_리스크관리(RMS)/2_가중치설정/준법감시_리스크관리(RMS)_가중치설정_필터_구분 RMS생보.saz |
| `risk:Report_03_G` | `P_리스크_정기보고서_03_신계약현황_생보` | Risk__Report_03.md | 준법/정기보고서 | .../2_3.신계약현황(생보)/준법감시_보고서_정기보고서_신계약현황(생보)_필터_기준분기 20220101~20220331.saz |
| `risk:Report_04_G` | `P_리스크_정기보고서_04_신계약현황_손보` | Risk__Report_04.md | 준법/정기보고서 | .../3_4.신계약현황(손보)/준법감시_보고서_정기보고서_신게약현황(손보)_필터_기준분기 20220101~20220331.saz |
| `risk:Report_04_S` | `P_리스크_정기보고서_04_신계약현황_손보` | Risk__Report_04.md | 준법/정기보고서 | .../3_4.신계약현황(손보)/준법감시_보고서_정기보고서_신게약현황(손보)_필터_기준분기 20220101~20220331.saz |
| `risk:Report_05_G` | `P_리스크_정기보고서_05_지점별실적` | Risk__Report_05.md | 준법/정기보고서 | .../4_5.(협회등록)지점별실적/준법감시_보고서_정기보고서_(협회등록)지점별실적_필터_기준분기 20220101~20220331.saz |
| `risk:Report_05_S` | `P_리스크_정기보고서_05_지점별실적` | Risk__Report_05.md | 준법/정기보고서 | .../4_5.(협회등록)지점별실적/준법감시_보고서_정기보고서_(협회등록)지점별실적_필터_기준분기 20220101~20220331.saz |
| `risk:Report_06_G` | `P_리스크_정기보고서_06_정착률` | Risk__Report_06.md | 준법/정기보고서 | .../5_6.13차월 설계사 정착율/준법감시_보고서_정기보고서_13차월설계사정착율_필터_기준분기 20220101~20220331.saz |
| `risk:Report_06_S` | `P_리스크_정기보고서_06_정착률` | Risk__Report_06.md | 준법/정기보고서 | .../5_6.13차월 설계사 정착율/준법감시_보고서_정기보고서_13차월설계사정착율_필터_기준분기 20220101~20220331.saz |
| `risk:Report_07_G` | `P_리스크_정기보고서_07_가동률` | Risk__Report_07.md | 준법/정기보고서 | .../6_7.설계사가동률/준법감시_보고서_정기보고서_설계사가동률_필터_기준분기 20220101~20220331.saz |
| `risk:Report_07_S` | `P_리스크_정기보고서_07_가동률` | Risk__Report_07.md | 준법/정기보고서 | .../6_7.설계사가동률/준법감시_보고서_정기보고서_설계사가동률_필터_기준분기 20220101~20220331.saz |
| `risk:RetentionRateDetail_s` | `P_리스크_유지율상세_조회` | Risk__RetentionRateDetail.md | 준법/유지율상세 | .../4_유지율상세/준법감시_세일즈모니터링_모니터링_유지율상세_필터_조직메가라이프_기준년월 202201_보험사전체_조회기준사업단_조직명포함(엑셀다운용).saz |
| `risk:SanctionsHis_rece_s` | `P_리스크_기관제재등록관리_조회` | Risk__SanctionsHis.md | 준법/기관제재 | .../1_기관제제등록관리/준법감시_제재현황_기관제제등록관리_필터_조직메가라이프_접수일자 20220101~20220630_전체.saz |
| `risk:SanctionsHis_s` | `P_FP제재이력_조회` | Risk__SanctionsHis.md | 준법/FP제재이력 | .../1_기관제제등록관리/준법감시_제재현황_기관제제등록관리_필터_조직메가라이프_접수일자 20220101~20220630_전체.saz |

### 준법감시 — 인라인 SQL 상세

- **`77.mega_test/sample:RiskDeposResrvDeb_s`**: 인라인 SQL — 위험예치준비금대차(리치) 조회 (테스트 서버)
- **`risk:RMSResultF_s`**: 인라인 SQL — 리스크평가(RMS) 결과 조회

## 본사관리

| SQL_ID | SP Name | Blueprint | 프론트 페이지 | SAZ 소스 |
|--------|---------|-----------|-------------|---------|
| `company:PasswordManage_s` | `P_PassWordLossRequestPgm_비밀번호재발급_조회` | Company__PasswordManage.md | 9_business-support/3_BUPasswordManage | fiddler/1_인사조직/9_사업단업무지원/2_사업단비번관리/인사조직_사업단업무지원_사업단비번관리.saz |
| `company:PopupManagePgm_s` | ❓ 미확인 | Company__PopupManagePgm.md |  | .../0_팝업관리_팡업관리_필터_사업단 메가라이프_게시기간202201_제목_사용유무.saz |

## 공통

| SQL_ID | SP Name | Blueprint | 프론트 페이지 | SAZ 소스 |
|--------|---------|-----------|-------------|---------|
| `common:Insure_s` | ❓ 미확인 | Contract__InsureMonthlyAchievementStatus.md |  | .../4_보험사지점코드신청/인사조직_보험사신청관리_보험사지점코드신청_필터_조직메가라이프_신청일자 20220101~20220131.saz |
| `common:SELECT_COMCODE` | ❓ 미확인 |  |  | .../수수료_예외처리(기타지급,공제)_예외처리(수입_지급)_필터_조직메가라이프_업적년월 202201_보험사전체_구간조회년월 202604~202605.saz |
| `common:SELECT_COMCODE_STR_RELATION` | ❓ 미확인 |  |  | .../2_업적총괄/통계관리_마감현황(본사DATA)_업적총괄_필터_조직메가라이프_조회기간 220101~220131_보험사생보교보생명.saz |
| `common:SELECT_GOODSKINDS_S` | ❓ 미확인 |  |  | .../2_미유지(연체,실효)/계약관리_계약관리(본사)_미유지(연체,실효)_필터_조직메가라이프_보험사생보교보생명_수납상태연체_계약년월 202201~202206.saz |
| `common:SY_MENU_ACCESS_LOG_i` | ❓ 미확인 |  |  | .../0_이전자금명세서/수수료_수입수수료_수입수수료등록_이전자금명세서_필터_조직메가라이프_업적년월 202201.saz |
| `common:comm_emp_org_yymm` | ❓ 미확인 |  |  | .../3_수당명세서(사업단)_시점별/수수료_수당명세서_수당명세서(사업단)시점별_필터_조직메가라이프_조회시점반영 202201.saz |
| `community:BO_BOARD_IS_READ_02` | `P_BO_BoardList_읽기등록` |  | 게시판 | fiddler/7_자동차/6_자동차_공지사항_필터_검색필드 드롭박스_검색어 검색창/6_자동차_공지사항_필터_검색필드 드롭박스_검색어 검색창.saz |
| `community:Bo_BoardList_s` | ❓ 미확인 | Community__Bo_BoardList.md |  | fiddler/7_자동차/6_자동차_공지사항_필터_검색필드 드롭박스_검색어 검색창/6_자동차_공지사항_필터_검색필드 드롭박스_검색어 검색창.saz |
| `community:BoardList_01_s` | `P_BO_BoardList_읽기등록` | Community__Bo_BoardList_Person.md | 게시판 | fiddler/6_준법감시/0_준법게시판/0_준법게시판/0_준법경영게시판/준법감시_준법게시판_준법게시판_준법경영게시판.saz |

---

## 수수료 파이프라인: 수수료계약업로드 → 집계 → 지급상세내역 다운 (2026-05-27 분석)

### XPLATFORM SQL_ID → SP 매핑 (집계 버튼)

| XPLATFORM SQL_ID | 실제 SP | 화면 (xfdl) | 버튼 | SAZ 검증 |
|---|---|---|---|---|
| `pay:FPInComeCalcPgm_iu` | `P_지급수수료계산_통합` | `PayEtcDeductIncome_MegaNet.xfdl` (예외처리[수입_지급]) | btn_05 (지급수수료 집계) | 파라미터 매칭 확인 |

**참고**: `pay:FPInComeCalcPgm_iu`라는 SP는 DB에 존재하지 않음. XPLATFORM WAS 내부 XML 매핑으로 `P_지급수수료계산_통합`에 라우팅됨. 파라미터 시그니처(업적년월→@마감일자, 점포코드→@본부코드, 등록사원코드→@등록자)로 확인.

**SAZ 검증 파일**:
```
fiddler/4_수수료/2_지급수수료/2_예외처리(기타지급,공제)/0_예외처리[수입_지급]/
├── 수수료_지급수수료_예외처리(기타지급 공제)_예외처리(수입_지급)_수수료집계버튼.saz  ← 집계 버튼
└── 수수료_예외처리(...).saz  ← 조회
```

### Phase 1: 수수료계약업로드 (Upload)

**SP**: `P_수수료계약_Upload_수입` (163줄)

| 본부코드 | 사업단 | WRITE 테이블 |
|---|---|---|
| `0000000003` | 메가리치 | `수수료계약업로드_수입_메가리치` |
| `0000004683` | 메가에프 | `수수료계약업로드_수입_메가에프` |
| 기타 | 나머지 | `수수료계약업로드_수입` |

### Phase 2: 집계 — P_지급수수료계산_통합 (536줄)

**파라미터**: `@마감일자 VARCHAR(8)`, `@본부코드 VARCHAR(10)`, `@등록자 VARCHAR(10)`, `@작업구분 VARCHAR(10)` (기본 '')

#### 메가라이프(0000000010) 하위 SP 호출 체인
```
P_지급수수료계산_통합
├── P_SY_대량작업이력생성 'i'              ← 작업 시작 로그
├── P_Pay_증권번호별수수료집계             ← 증권번호별 수수료 데이터 집계 (1466줄)
├── P_수수료상세_사원_CJLIFE              ← 수수료상세 계산 (622줄, 수수료계약업로드_수입 읽음!)
├── P_수수료상세_기유지지급액업로드_MCB    ← 기유지 업로드 데이터 반영 (218줄)
├── P_수수료집계_사원_백분율방식           ← 최종 집계: 적립금, 미환수, 세금 계산 (380줄)
├── UPDATE 수수료상세_사원                 ← 계약자명/계약일자/상품명 보정
└── P_SY_대량작업이력생성 'e'              ← 작업 종료 로그
```

#### 사업단별 하위 SP 분기

| 본부코드 | 사업단 | 상세SP | 집계SP |
|---|---|---|---|
| `0000000012` | 메가웰스 | P_수수료상세_사원_아이팜스 | P_수수료집계_사원_아이팜스 |
| `0000000010` | 메가라이프 | P_수수료상세_사원_CJLIFE | P_수수료집계_사원_백분율방식 |
| `0000000006` | 메가금융서비스 | P_수수료상세_사원_메가부산 | P_수수료집계_사원_백분율방식 |
| `0000000767` | 솔로몬 | P_수수료상세_사원_표준공통 | P_수수료집계_사원_표준공통 |
| `0000000008` | 미래라이프 | P_수수료상세_사원_미래라이프 + 관리자 + 수입방식 | P_수수료집계_사원_미래라이프 |
| `0000000003` | 메가리치 | P_수수료상세_사원_메가리치_NEW | P_수수료집계_사원_메가리치_NEW |
| `0000004683` | 메가에프 | P_수수료상세_사원_메가에프 + 성과 | P_수수료집계_사원_메가에프 |
| `0000000004` | 메가밸류 | P_수수료상세_사원_표준공통_메가밸류 | P_수수료집계_사원_표준공통_메가밸류 |
| `0000000013` | 우리나라 | P_수수료상세_사원_표준공통_우리나라 | P_수수료집계_사원_표준공통_우리나라 |
| 표준 10개 | 더존인스,메가라펫,메가본사 등 | P_수수료상세_사원_표준공통 | P_수수료집계_사원_표준공통 |
| `0000000835` | 메가엔에스아이 | P_수수료상세_사원_표준공통 | P_수수료집계_사원_표준공통 |

#### 하위 SP별 WRITE 대상 (메가라이프 기준)

**P_Pay_증권번호별수수료집계** (1466줄):
| 테이블 | 작업 | 라인 |
|---|---|---|
| `Pay_증권번호별수수료` | DELETE+INSERT | L1301,L1303,L1306,L1419,L1422 |
| `증번관리_NEW` | DELETE+INSERT | L1209,L1211,L1241,L1253,L1274 |
| `Pay_수수료_예외처리2` | DELETE+INSERT | L1366,L1392,L1401 |
| `수수료지급집계이력` | INSERT | L92,L1342,L1359,L1457 (로그) |

**P_수수료상세_사원_CJLIFE** (622줄):
| 테이블 | 작업 | 라인 | 비고 |
|---|---|---|---|
| `수수료계약업로드_수입` | UPDATE | L149,L158 | 조직정보 보정 |
| `수수료상세_사원` | DELETE+INSERT | L567,L569,L590 | **핵심 중간 결과** |
| ↑ READ: `수수료계약업로드_수입` | | L188 | 업로드 데이터를 읽는 지점 |

**P_수수료상세_기유지지급액업로드_MCB** (218줄):
| 테이블 | 작업 | 라인 |
|---|---|---|
| `수수료기유지지급액업로드` | UPDATE | L22,L28 (처리여부 플래그) |
| `수수료상세_사원` | INSERT | L104,L135,L162,L189 |

**P_수수료집계_사원_백분율방식** (380줄):
| 테이블 | 작업 | 라인 |
|---|---|---|
| `수수료적립` | DELETE+INSERT | L260,L263 |
| `미환수마스터` | DELETE+INSERT | L304,L317 |
| `수수료집계_사원` | DELETE+INSERT | L345,L348 |

**P_지급수수료계산_통합 직접**:
| 테이블 | 작업 | 라인 | 조건 |
|---|---|---|---|
| `수수료상세_사원` | UPDATE | L482,L499,L514 | 메가리치/메가에프 제외 |
| `SY_대량작업이력` | INSERT+UPDATE | L83,L532 | via P_SY_대량작업이력생성 |

### Phase 3: 지급상세내역 다운 (Download)

**READ ONLY** — `수수료상세_사원` 테이블에서 조회

### WRITE 테이블 전체 요약

**핵심 (테스트 Entity 필수)**:
| # | DB 테이블 | Java Entity | 모듈 | SP 작업 |
|---|---|---|---|---|
| 1 | `수수료계약업로드_수입` | `CommissionContractUploadSO` | module-5 | INSERT(업로드) + UPDATE(CJLIFE) |
| 2 | `수수료상세_사원` | `CommissionDetailEmployee` | module-5 | DELETE+INSERT(CJLIFE,MCB) + UPDATE(통합) |
| 3 | `수수료집계_사원` | `CommissionSummaryEmployee` | module-5 | DELETE+INSERT(백분율방식) |
| 4 | `Pay_증권번호별수수료` | `PayPolicyNumberCommission` | module-5 | DELETE+INSERT(증권번호별집계) |
| 5 | `수수료적립` | `CommissionAccumulation` | module-5 | DELETE+INSERT(백분율방식) |
| 6 | `미환수마스터` | `UnrecoveredMaster` | module-5 | DELETE+INSERT(백분율방식) |
| 7 | `수수료기유지지급액업로드` | `CommissionGMaintenancePaymentOUpload` | module-5 | UPDATE(MCB) |

**보조 (선택적)**:
| # | DB 테이블 | Java Entity | 모듈 | SP 작업 |
|---|---|---|---|---|
| 8 | `증번관리_NEW` | `CollectionNumberManagementNew` | module-3 | DELETE+INSERT(증권번호별집계) |
| 9 | `Pay_수수료_예외처리2` | `PayCommissionException2` | module-5 | DELETE+INSERT(증권번호별집계) |
| 10 | `수수료지급집계이력` | `CommissionPaymentSummaryHistory` | module-5 | INSERT(로그) |
| 11 | `SY_대량작업이력` | `SyDRJOHistory` | module-9 | INSERT+UPDATE(로그) |

### P_총지급수수료집계_사원 (별도 프로세스, 703줄)

PayTotalCalcPgm.xfdl에서 호출. `pay:FPInComeCalcPgm_iu`와는 **별도 프로세스**. EXEC 0건 (하위 SP 호출 없음).

| 테이블 | 작업 | 라인 |
|---|---|---|
| `수수료집계_사원` | DELETE+INSERT | L681,L684-697 |
| `Pay_미환수마스터` | DELETE+INSERT | L537,L541-543 |
| `Pay_미환수상세` | DELETE+INSERT | L538,L547-564 |
| `경리_외부채권압류관리` | UPDATE(reset)+UPDATE(set) | L575-584,L644-654 |
| `경리_외부채권압류관리_상세` | DELETE+INSERT | L660,L663-671 |

### 관련 SP 파일 위치

```
docs/stored_procedures/procedures/
├── P_총지급수수료집계_사원.sql              (703줄)
├── P_수수료계약_Upload_수입.sql             (163줄)
├── P_수수료상세_사원_CJLIFE.sql             (622줄)
├── P_지급수수료_수수료합계_저장.sql          (206줄)
├── P_수입수수료인사예외처리_Excel.sql        (86줄)
├── P_수수료기유지금액Upload_표준.sql         (160줄)

DB에만 존재 (docs에 파일 없음):
├── P_지급수수료계산_통합                    (536줄)
├── P_Pay_증권번호별수수료집계               (1466줄)
├── P_수수료상세_기유지지급액업로드_MCB       (218줄)
├── P_수수료집계_사원_백분율방식              (380줄)
└── P_SY_대량작업이력생성                    (56줄)
```

---

## 공통 SQL_ID

모든 화면에서 공통 사용 (화면별 고유 비즈니스 로직 없음)

| SQL_ID | 설명 | SP |
|--------|------|-----|
| `insaorg:sel_org_combo_mega` | 조직 콤보박스 데이터 조회 (공통) | 없음 |
| `insaorg:sel_org_combo_mega_test` | 조직 콤보박스 데이터 조회 (테스트) | 없음 |
| `insaorg:sel_sawon_tree` | 사원 조직트리 조회 | 없음 |
| `common:SY_MENU_ACCESS_LOG_i` | 메뉴 접근 로그 기록 INSERT | 없음 |
| `common:SELECT_COMCODE` | 공통코드 조회 | 없음 |
| `common:SELECT_COMCODE2` | 공통코드2 조회 | 없음 |
| `common:SELECT_COMCODE_STR_RELATION` | 공통코드 연관 조회 | 없음 |
| `common:SELECT_GOODSKINDS_S` | 상품종류 코드 조회 | 없음 |
| `common:Insure_s` | 보험사 목록 조회 | 없음 |
| `common:comm_emp_org_yymm` | 사원 조직 월도별 조회 | 없음 |
| `insaorg:AuthChange_01_s` | 권한 변경 — P_AuthChange_권한관리 | P_AuthChange_권한관리.sql |
| `insaorg:AuthChange_02_s` | 권한 변경 상세 — P_AuthChange_권한관리 | P_AuthChange_권한관리.sql |

## SQL_ID 형식 설명

```
형식: [도메인/]모듈:서비스명_s

예시:
  pay:PayMasterF_s         → 수수료 모듈, PayMasterF 서비스
  10.metlife/statics:Achievement_s → 메트라이프 도메인, statics 모듈
  insaorg:SawonRegPgm_01_s → 인사조직 모듈, 01번 서브쿼리
  2.mega/pay:PayEtcDeductIncome_MegaNet_s → mega 도메인

접미사: _s (조회), _s1/_s2 (서브쿼리), _hs (고액), _csv_s (엑셀)
```

