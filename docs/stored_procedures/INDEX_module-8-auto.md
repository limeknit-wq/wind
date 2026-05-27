# module-8-auto — SP 인덱스

총 44개 SP

## 참조 테이블 (56개)

- CTE_FP_UPLOADDATA_PAY
- FAV5_ACCOUNT_CLOSE
- FAV5_CAR_PAY_RATE_VER2
- FAV5_PREMIUM_PAYDATA_CAR
- F_ORG_TopDown
- F_ORG_TopDown_과거시점조직연동
- GASYS
- IS_CARCONTRACTINFO_M
- IS_INCOMEDETAIL
- IS_INCOMEITEMCODE
- IS_INCOMERESULT
- IS_INCOMERESULT_FP
- IS_INCOMETOTAL
- IS_INCOMETOTAL_FP
- PC
- RAW2_DB손보_자동차
- RAW2_KB손보_자동차
- RAW2_MG손보_자동차비례
- RAW2_MG손보_자동차성과
- RAW2_롯데손보_자동차
- RAW2_롯데손보_자동차_NEW
- RAW2_롯데손보_자동차성과
- RAW2_메리츠화재_자동차
- RAW2_삼성화재_자동차
- RAW2_하나손보_자동차
- RAW2_한화손보_자동차
- RAW2_현대해상_자동차비례
- RAW2_현대해상_자동차성과
- RAW2_흥국화재_자동차
- RAW_KB손보_자동차
- RAW_MG손보_자동차
- RAW_메리츠화재_자동차
- RAW_자동차
- RAW_한화손보_자동차
- RAW_현대해상_자동차비례
- RAW_흥국화재_자동차
- SY_HRCODE
- SY_마감관리_지사수수료_정산마감
- gasys
- sysobjects
- ums_data
- ums_log
- 사원마스터
- 사원마스터V
- 사원마스터v
- 자동차_계약마스터V
- 자동차_계약마스터_NEW_V
- 자동차_비교견적_V
- 자동차_비교견적_신청
- 자동차_비교견적_첨단안전장치
- 자동차_채번마스터
- 자동차비교견적
- 자동차비교견적_결과
- 자동차비교견적_추가부속품
- 자동차비교견적_특별요율
- 점포마스터

## SP 목록

| SP Name | Lines | Referenced Tables |
|---------|-------|-------------------|
| P_FPInComeCalcDataPgm_자동차_기초생성 | 396 | CTE_FP_UPLOADDATA_PAY, FAV5_CAR_PAY_RATE_VER2, FAV5_PREMIUM_PAYDATA_CAR, F_ORG_TopDown_과거시점조직연동, IS_CARCONTRACTINFO_M 외 4개 |
| P_FPInComeCalcDataPgm_자동차_저장 | 222 | FAV5_ACCOUNT_CLOSE, FAV5_PREMIUM_PAYDATA_CAR |
| P_InComePgm_S_팀별_자동차 | 911 | F_ORG_TopDown_과거시점조직연동, IS_INCOMEDETAIL, IS_INCOMEITEMCODE, IS_INCOMERESULT, IS_INCOMERESULT_FP 외 6개 |
| P_M자동차_만기리스트 | 148 | F_ORG_TopDown, 사원마스터v, 자동차_계약마스터_NEW_V |
| P_M자동차_만기리스트_V2 | 154 | F_ORG_TopDown, 사원마스터v, 자동차_계약마스터_NEW_V |
| P_M자동차_만기리스트_상세 | 36 | 자동차_계약마스터V |
| P_M자동차_비교견적_신청 | 121 | 자동차_계약마스터_NEW_V, 자동차_비교견적_신청 |
| P_M자동차_비교견적_신청_조회 | 112 | GASYS, 자동차_비교견적_신청 |
| P_M자동차_비교견적_신청_조회_ERP | 141 | F_ORG_TopDown, gasys, 사원마스터, 사원마스터V, 자동차_비교견적_신청 |
| P_M자동차_비교견적_조회 | 182 | F_ORG_TopDown, 사원마스터V, 자동차_비교견적_V, 자동차비교견적 |
| P_M자동차_비교견적_조회_상세 | 78 | SY_HRCODE, 사원마스터V, 자동차_비교견적_V, 자동차비교견적_결과 |
| P_RAW2_DB손보_자동차 | 1 | RAW2_DB손보_자동차 |
| P_RAW2_KB손보_자동차 | 1 | RAW2_KB손보_자동차 |
| P_RAW2_MG손보_자동차비례 | 1 | RAW2_MG손보_자동차비례 |
| P_RAW2_MG손보_자동차성과 | 1 | RAW2_MG손보_자동차성과 |
| P_RAW2_롯데손보_자동차 | 1 | RAW2_롯데손보_자동차 |
| P_RAW2_롯데손보_자동차_NEW | 1 | RAW2_롯데손보_자동차_NEW |
| P_RAW2_롯데손보_자동차성과 | 1 | RAW2_롯데손보_자동차성과 |
| P_RAW2_메리츠화재_자동차 | 1 | RAW2_메리츠화재_자동차 |
| P_RAW2_삼성화재_자동차 | 1 | RAW2_삼성화재_자동차 |
| P_RAW2_하나손보_자동차 | 1 | RAW2_하나손보_자동차 |
| P_RAW2_한화손보_자동차 | 1 | RAW2_한화손보_자동차 |
| P_RAW2_현대해상_자동차비례 | 1 | RAW2_현대해상_자동차비례 |
| P_RAW2_현대해상_자동차성과 | 1 | RAW2_현대해상_자동차성과 |
| P_RAW2_흥국화재_자동차 | 1 | RAW2_흥국화재_자동차 |
| P_RAW_KB손보_자동차 | 1 | RAW_KB손보_자동차 |
| P_RAW_MG손보_자동차 | 1 | RAW_MG손보_자동차 |
| P_RAW_메리츠화재_자동차 | 1 | RAW_메리츠화재_자동차 |
| P_RAW_한화손보_자동차 | 1 | RAW_한화손보_자동차 |
| P_RAW_현대해상_자동차비례 | 1 | RAW_현대해상_자동차비례 |
| P_RAW_흥국화재_자동차 | 1 | RAW_흥국화재_자동차 |
| P_자동차_FAX발송 | 41 | ums_data, ums_log, 자동차비교견적 |
| P_자동차_공용코드_조회 | 158 | SY_HRCODE, gasys |
| P_자동차_만기리스트 | 145 | F_ORG_TopDown, gasys, 자동차_계약마스터V, 자동차_계약마스터_NEW_V |
| P_자동차_비교견적 | 359 | gasys, 사원마스터, 자동차비교견적, 자동차비교견적_결과, 자동차비교견적_추가부속품 외 1개 |
| P_자동차_비교견적_결과 | 105 | SY_HRCODE, 자동차비교견적, 자동차비교견적_결과 |
| P_자동차_비교견적_조직별_조회 | 160 | F_ORG_TopDown, gasys, 사원마스터v, 자동차비교견적 |
| P_자동차_비교견적_조회 | 168 | F_ORG_TopDown, gasys, 사원마스터, 사원마스터V, 자동차비교견적 |
| P_자동차_비교견적_첨단안전장치 | 41 | 자동차_비교견적_첨단안전장치, 자동차비교견적, 자동차비교견적_특별요율 |
| P_자동차_비교견적_추가부속품 | 77 | gasys, 자동차비교견적, 자동차비교견적_추가부속품 |
| P_자동차_비교견적_출력 | 157 | SY_HRCODE, gasys, 사원마스터v, 자동차비교견적, 자동차비교견적_결과 |
| P_자동차_비교견적_특별요율 | 64 | gasys, 자동차비교견적, 자동차비교견적_특별요율 |
| P_자동차_비교견적_현황조회 | 486 | F_ORG_TopDown, gasys, 사원마스터v, 자동차비교견적 |
| P_자동차채번 | 41 | 자동차_채번마스터 |
