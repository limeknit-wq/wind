# module-6-accounting — SP 인덱스

총 45개 SP

## 참조 테이블 (61개)

- BR_BRANCH_DEDUCT
- BR_DIVISION_PREMIUM_ACCOUNT
- FA
- FI_FP_ACCOUNT
- F_ORG_TopDown
- F_ORG_TopDown_과거시점조직연동
- F_ORG_TopDown_현시점
- IS_ACCCOMPANY
- IS_ACCOUNTMASTER
- IS_BROCHURE
- IS_FP_ACCOUNT_CHANGE
- IS_FP_ACCOUNT_CHANGE_FILE
- IS_INCOMETOTAL
- IS_PAYINGOUT
- MMS_LOG
- OG_DEPT
- Pay_보류자관리v
- Pay_증권번호별수수료v
- Pay_지급수수료_예외처리_지급공제
- RAW_KB손보_응시료공제
- RAW_KB손보_통신요금공제
- RAW_교보생명_공제내역
- RAW_기타공제_엑셀
- SC_LOG
- SY_HRCODE
- SY_LOGIN_ACCESS_LOG
- SY_SYSUSER
- SY_마감관리_공제
- mega
- pay_수수료_예외처리2
- update
- 경리_외부채권압류관리
- 경리_외부채권압류관리_상세
- 마감마스터_통장시재표
- 사원_FP입보관리
- 사원_계좌정보
- 사원_상세1
- 사원마스터
- 사원마스터V
- 사원마스터_시점별v
- 사원마스터v
- 수수료집계_사원
- 시재표_기타거래내역
- 시재표_당기순이익
- 시재표_은행거래내역
- 없음
- 점포_계좌마스터
- 점포마스터
- 점포마스터V
- 점포마스터_시점별v
- 지사공제_기본공제내역
- 지사공제_기타공제1_기타항목
- 지사공제_기타공제1_상조용품
- 지사공제_기타공제1_증권파일
- 지사공제_기타공제1_화재보험
- 지사공제_기타공제2
- 지사공제_기타공제_항목관리
- 지사공제_기타공제내역
- 지사공제_기타공제내역_상세
- 지사공제_선지급등록
- 지사공제_선지급상환등록_이자

## SP 목록

| SP Name | Lines | Referenced Tables |
|---------|-------|-------------------|
| P_AccBondMag_채권압류_저장 | 196 | 경리_외부채권압류관리, 경리_외부채권압류관리_상세 |
| P_AccBondMag_채권압류_조회 | 52 | F_ORG_TopDown, 경리_외부채권압류관리, 사원마스터V |
| P_AccBondMag_채권압류상세_조회 | 45 | 경리_외부채권압류관리_상세, 사원마스터V |
| P_DeductionReportManagement_본사공제내역총괄 | 1107 | BR_DIVISION_PREMIUM_ACCOUNT, IS_ACCCOMPANY, IS_PAYINGOUT, OG_DEPT, SY_HRCODE 외 1개 |
| P_EtcDeduct02_Pgm_기타공제2_저장 | 81 | 지사공제_기타공제2 |
| P_EtcDeduct02_Pgm_기타공제2_조회 | 94 | F_ORG_TopDown, F_ORG_TopDown_과거시점조직연동, 지사공제_기타공제2, 지사공제_기타공제_항목관리, 지사공제_선지급등록 외 1개 |
| P_EtcDeduct02_Pgm_기타공제2_지사간대체_전월복사 | 70 | F_ORG_TopDown, 점포마스터V, 지사공제_기타공제2, 지사공제_기타공제_항목관리, 지사공제_선지급등록 외 1개 |
| P_EtcDeductItemListPgm_기타공제항목관리_저장 | 124 | 지사공제_기타공제_항목관리 |
| P_EtcDeductItemListPgm_기타공제항목관리_조회 | 67 | 지사공제_기타공제_항목관리 |
| P_FPDepositAccount_FP입금계좌_저장 | 90 | FI_FP_ACCOUNT, 사원_계좌정보, 사원마스터 |
| P_FPDepositAccount_FP입금계좌_조회 | 129 | FA, FI_FP_ACCOUNT, F_ORG_TopDown, SY_HRCODE, 사원_계좌정보 외 1개 |
| P_FpAccountChangeFileDel | 14 | IS_FP_ACCOUNT_CHANGE_FILE |
| P_FpAccountChangeFile_iu | 22 | IS_FP_ACCOUNT_CHANGE_FILE |
| P_FpAccountChangeFile_s | 24 | IS_FP_ACCOUNT_CHANGE_FILE |
| P_FpAccountChange_d | 16 | IS_FP_ACCOUNT_CHANGE |
| P_FpAccountChange_iu | 74 | IS_FP_ACCOUNT_CHANGE, 사원마스터 |
| P_FpAccountChange_s | 69 | F_ORG_TopDown_현시점, IS_FP_ACCOUNT_CHANGE, SY_HRCODE, 사원_상세1, 사원마스터 외 1개 |
| P_JisaDeductPgm_PRE_지사공제리스트_구탐스 | 66 | BR_BRANCH_DEDUCT, F_ORG_TopDown, OG_DEPT |
| P_JisaDeductPgm_지사공제리스트 | 417 | F_ORG_TopDown, F_ORG_TopDown_과거시점조직연동, IS_BROCHURE, SY_마감관리_공제, 사원_FP입보관리 외 12개 |
| P_JisaDeductPgm_지사공제리스트_0831 | 330 | F_ORG_TopDown_과거시점조직연동, IS_BROCHURE, 사원_FP입보관리, 점포마스터, 지사공제_기타공제1_기타항목 외 8개 |
| P_JisaDeductPgm_지사공제리스트_세부항목 | 229 | F_ORG_TopDown, MMS_LOG, SC_LOG, 사원_FP입보관리, 사원마스터 외 12개 |
| P_JisaEtcDeduct_지사기타공제_기타항목 | 78 | 지사공제_기타공제1_기타항목 |
| P_JisaEtcDeduct_지사기타공제_상조용품 | 133 | 지사공제_기타공제1_상조용품 |
| P_JisaEtcDeduct_지사기타공제_조회 | 102 | F_ORG_TopDown, 사원마스터, 사원마스터v, 점포마스터, 지사공제_기타공제1_기타항목 외 3개 |
| P_JisaEtcDeduct_지사기타공제_증권파일 | 78 | 지사공제_기타공제1_증권파일 |
| P_JisaEtcDeduct_지사기타공제_화재보험 | 94 | 지사공제_기타공제1_화재보험 |
| P_JisaOrJijumDeductMaking_지사지점별기본공제_수정 | 31 | 지사공제_기본공제내역 |
| P_JisaOrJijumDeductMaking_지사지점별기본공제_자료생성 | 102 | IS_INCOMETOTAL, 점포마스터, 지사공제_기본공제내역 |
| P_JisaOrJijumDeductMaking_지사지점별기본공제_조회 | 47 | F_ORG_TopDown_과거시점조직연동, 지사공제_기본공제내역 |
| P_RAW_KB손보_응시료공제 | 2 | RAW_KB손보_응시료공제 |
| P_RAW_KB손보_통신요금공제 | 2 | RAW_KB손보_통신요금공제 |
| P_RAW_교보생명_공제내역 | 2 | RAW_교보생명_공제내역 |
| P_RAW_기타공제_엑셀_저장 | 101 | RAW_기타공제_엑셀, SY_HRCODE, 없음 |
| P_RAW_기타공제_엑셀_조회삭제 | 65 | Pay_지급수수료_예외처리_지급공제, RAW_기타공제_엑셀, SY_HRCODE, 사원마스터, 없음 |
| P_SyAccountMst_저장 | 108 | IS_ACCOUNTMASTER, 점포_계좌마스터 |
| P_SyAccountMst_조회 | 30 | 점포_계좌마스터 |
| P_경리회계_인별지급파일 | 94 | F_ORG_TopDown, F_ORG_TopDown_과거시점조직연동, Pay_보류자관리v, SY_HRCODE, 사원_계좌정보 외 2개 |
| P_시재표_기타거래내역 | 106 | 마감마스터_통장시재표, 시재표_기타거래내역 |
| P_시재표_기타거래내역조회 | 92 | 마감마스터_통장시재표, 시재표_기타거래내역, 점포마스터 |
| P_시재표_당기순이익계산 | 209 | SY_HRCODE, mega, update, 마감마스터_통장시재표, 시재표_기타거래내역 외 3개 |
| P_시재표_당기순이익계산_이전자금 | 194 | Pay_증권번호별수수료v, pay_수수료_예외처리2, 시재표_당기순이익 |
| P_시재표_은행거래내역 | 110 | 마감마스터_통장시재표, 시재표_은행거래내역 |
| P_시재표_은행거래내역_파일관리 | 28 | 시재표_은행거래내역 |
| P_시재표_은행거래내역조회 | 73 | 마감마스터_통장시재표, 시재표_은행거래내역, 점포마스터 |
| USP_SY_Login_Access_Log_Save01 | 70 | SY_LOGIN_ACCESS_LOG, SY_SYSUSER, 사원마스터 |
