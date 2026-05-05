# Pay\IncomePgm_S_TEAM.xfdl

## API Calls (3)

**1. line 744** — callback: `fn_afterDataSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 765** — callback: `fn_afterIsrHeadSetting`
- args: `"업적년월="+sDate+" 보험사코드="+sInsureCd`
- outDatasets: ds_head=ds_output

**3. line 833** — callback: `fn_afterPopup`
- args: `"보험사코드="+sInsureCd+" 업적년월="+sDate`
- outDatasets: ds_PayRateEx=ds_output_p

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |
| 보험사코드 | STRING | 256 |
| 조직코드 | STRING | 256 |
| 사원코드 | STRING | 20 |
| 작업자 | STRING | 20 |
| 작업자권한 | STRING | 10 |

### `ds_list` (89 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 10 |
| Column0 | STRING | 256 |
| Column1 | STRING | 256 |
| Column2 | STRING | 256 |
| Column3 | STRING | 256 |
| Column4 | STRING | 256 |
| Column5 | STRING | 256 |
| Column6 | STRING | 256 |
| Column7 | STRING | 256 |
| Column8 | STRING | 256 |
| Column9 | STRING | 256 |
| Column10 | STRING | 256 |
| Column11 | STRING | 256 |
| Column12 | STRING | 256 |
| Column13 | STRING | 256 |
| Column14 | STRING | 256 |
| Column15 | STRING | 256 |
| Column16 | STRING | 256 |
| Column17 | STRING | 256 |
| Column18 | STRING | 256 |
| Column19 | STRING | 256 |
| Column20 | STRING | 256 |
| Column21 | STRING | 256 |
| Column22 | STRING | 256 |
| Column23 | STRING | 256 |
| Column24 | STRING | 256 |
| Column25 | STRING | 256 |
| Column26 | STRING | 256 |
| Column27 | STRING | 256 |
| Column28 | STRING | 256 |
| Column29 | STRING | 256 |
| Column30 | STRING | 256 |
| Column31 | STRING | 256 |
| Column32 | STRING | 256 |
| Column33 | STRING | 256 |
| Column34 | STRING | 256 |
| Column35 | STRING | 256 |
| Column36 | STRING | 256 |
| Column37 | STRING | 256 |
| Column38 | STRING | 256 |
| Column39 | STRING | 256 |
| Column40 | STRING | 256 |
| Column41 | STRING | 256 |
| Column42 | STRING | 256 |
| Column43 | STRING | 256 |
| Column44 | STRING | 256 |
| Column45 | STRING | 256 |
| Column46 | STRING | 256 |
| Column47 | STRING | 256 |
| Column48 | STRING | 256 |
| Column49 | STRING | 256 |
| Column50 | STRING | 256 |
| Column51 | STRING | 256 |
| Column52 | STRING | 256 |
| Column53 | STRING | 256 |
| Column54 | STRING | 256 |
| Column55 | STRING | 256 |
| Column56 | STRING | 256 |
| Column57 | STRING | 256 |
| Column58 | STRING | 256 |
| Column59 | STRING | 256 |
| Column60 | STRING | 256 |
| Column61 | STRING | 256 |
| Column62 | STRING | 256 |
| Column63 | STRING | 256 |
| Column64 | STRING | 256 |
| Column65 | STRING | 256 |
| Column66 | STRING | 256 |
| Column67 | STRING | 256 |
| Column68 | STRING | 256 |
| Column69 | STRING | 256 |
| Column70 | STRING | 256 |
| Column71 | STRING | 256 |
| Column72 | STRING | 256 |
| Column73 | STRING | 256 |
| Column74 | STRING | 256 |
| Column75 | STRING | 256 |
| Column76 | STRING | 256 |
| Column77 | STRING | 256 |
| Column78 | STRING | 256 |
| Column79 | STRING | 256 |
| Column80 | STRING | 256 |
| Column90 | STRING | 256 |
| Column91 | STRING | 256 |
| NO_SORT1 | STRING | 256 |
| NO_SORT2 | STRING | 256 |
| NO_SORT3 | STRING | 256 |
| NO_SORT4 | STRING | 256 |
| ROW_TYPE | STRING | 256 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (29)
- `st_STitle`: 집계
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 구분
- `stc_01`: 15
- `stc_06`: 15
- `stc_10`: 15
- `sta_cdAuthority01`: 보험사
- `stc_02`: 15
- `sta_cdAuthority00`: 업적년월
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 5
- `sta_ynRetire02`: 조회기준
- `stc_07`: 15
- `stc_11`: 20
- `sta_FP`: 모집인(FP)
- `stc_08`: 15
- `stc_12`: 5
- `stc_13`: 20
- `stc_14`: 20
- `stc_40`: 15
- `Static00`: ※ 아래 리스트에서 지사/지점을 선택 후       버튼을 누르세요.
- `Static01`: ※ 더블클릭시 수입수수료 정산결과 상세 조회 팝업 (단,회사계,지사계 제외)

### Input Controls (5)
- **Edit** (2): edt_FPcd, edt_FPnm
- **Combo** (1): cbo_Insure
- **Radio** (2): Radio00, Radio01

### Combo/Radio Options
- **Radio00** (Radio): L=생보 | N=손보
- **Radio01** (Radio): A=본부별 | B=지사별 | C=지점별 | D=팀별 | E=FP별

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd.value` ↔ `ds_info.NO_EMP`
- `div_search.edt_FPnm.value` ↔ `ds_info.NM_EMP`

### Grid Columns

**`exGrd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | Column1 | Column1 |  |
| 2 | Column2 | Column2 |  |
| 3 | Column3 | Column3 |  |
| 4 | Column4 | Column4 |  |
| 5 | Column5 | Column5 |  |
| 6 | Column6 | Column6 |  |
| 7 | Column7 | Column7 |  |
| 8 | Column8 | Column8 |  |
| 9 | Column9 | Column9 |  |
| 10 | Column10 | Column10 |  |
| 11 | Column11 | Column11 |  |
| 12 | Column12 | Column12 |  |
| 13 | Column13 | Column13 |  |
| 14 | Column14 | Column14 |  |
| 15 | Column15 | Column15 |  |
| 16 | Column16 | Column16 |  |
| 17 | Column17 | Column17 |  |
| 18 | Column18 | Column18 |  |
| 19 | Column19 | Column19 |  |
| 20 | Column20 | Column20 |  |
| 21 | Column21 | Column21 |  |
| 22 | Column22 | Column22 |  |
| 23 | Column23 | Column23 |  |
| 24 | Column24 | Column24 |  |
| 25 | Column25 | Column25 |  |
| 26 | Column26 | Column26 |  |
| 27 | Column27 | Column27 |  |
| 28 | Column28 | Column28 |  |
| 29 | Column29 | Column29 |  |
| 30 | Column30 | Column30 |  |
| 31 | Column31 | Column31 |  |
| 32 | Column32 | Column32 |  |
| 33 | Column33 | Column33 |  |
| 34 | Column34 | Column34 |  |
| 35 | Column35 | Column35 |  |
| 36 | Column36 | Column36 |  |
| 37 | Column37 | Column37 |  |
| 38 | Column38 | Column38 |  |
| 39 | Column39 | Column39 |  |
| 40 | Column40 | Column40 |  |
| 41 | Column41 | Column41 |  |
| 42 | Column42 | Column42 |  |
| 43 | Column43 | Column43 |  |
| 44 | Column44 | Column44 |  |
| 45 | Column45 | Column45 |  |
| 46 | Column46 | Column46 |  |
| 47 | Column47 | Column47 |  |
| 48 | Column48 | Column48 |  |
| 49 | Column49 | Column49 |  |
| 50 | Column50 | Column50 |  |
|  | Column0 | Column0 |  |

**`exGrd_list` (format=`ISR101`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 신계약
 보험료 | Column11 |  |
| 9 | GAP | Column12 |  |
| 10 | 신계약
 CGAP | Column13 |  |
| 11 | 당월
 NGAP | Column14 |  |
| 12 | 수수료부문 | Column15 |  |
| 12 | 고객설계
 (21%) | Column15 |  |
| 13 | 계약유지
 (21%) | Column16 |  |
| 14 | 성과 | Column17 |  |
| 15 | 퀄리티 | Column18 |  |
| 16 | 오버라이딩 | Column19 |  |
| 17 | Kyobo
 Family | Column25 |  |
| 18 | Loyal Office | Column26 |  |
| 19 | OA
 (100%) | Column49 |  |
| 20 | 기타수수료 | Column28 |  |
| 21 | 미지급수수료
 지급 | Column29 |  |
| 22 | 공제부문 | Column23 |  |
| 22 | 수수료환수 | Column23 |  |
| 23 | 기타공제 | Column24 |  |
| 24 | OA환수 | Column50 |  |
| 25 | 미지급
 수수료 | Column30 |  |
| 26 | Promotion | Column20 |  |
| 26 | 본사 | Column20 |  |
| 27 | 지사 | Column21 |  |
| 28 | FP | Column37 |  |
| 29 | 지역 | Column22 |  |
| 30 | 지급총액 | Column34 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR102`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 월초P | Column11 |  |
| 9 | 초회P | Column12 |  |
| 10 | 환산P | Column13 |  |
| 11 | 환수환산P | Column14 |  |
| 12 | 당월정산P | Column15 |  |
| 13 | 유지율(%) | Column31 |  |
| 14 | 수수료부문 | Column16 |  |
| 14 | 신계약관리 | Column16 |  |
| 15 | 판매촉진 | Column17 |  |
| 16 | 성과보너스
 (조기정착) | Column18 |  |
| 17 | 임차지원비 | Column20 |  |
| 18 | 사무지원비 | Column21 |  |
| 19 | 일시납 | Column19 |  |
| 20 | 기타수수료 | Column23 |  |
| 21 | 공제계 | Column28 |  |
| 21 | 수수료환수 | Column28 |  |
| 22 | 임차환수 | Column30 |  |
| 23 | 기타공제 | Column29 |  |
| 24 | Promotion(전월) | Column24 |  |
| 24 | 본사 | Column24 |  |
| 25 | 지사 | Column22 |  |
| 26 | FP | Column37 |  |
| 27 | 지역 | Column25 |  |
| 28 | 지급총액 | Column39 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR103`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 월납
 기준P | Column11 |  |
| 9 | 환산
 초회P | Column12 |  |
| 10 | 환산(부활)
 환산초회P | Column13 |  |
| 11 | 정산
 초회P | Column14 |  |
| 12 | 2-13
 유지율(%) | Column15 | ##.# |
| 13 | 지표값 | Column33 |  |
| 14 | 가삭감율(%) | Column16 |  |
| 15 | 수수료부문 | Column18 |  |
| 15 | 모집수수료 | Column18 |  |
| 16 | 계약관리
 수수료 | Column17 |  |
| 17 | 성과수수료 | Column19 |  |
| 18 | 성과유지
 수수료 | Column23 |  |
| 19 | 운영수수료
 (OA) | Column49 |  |
| 20 | 유지관리
 수수료 | Column24 |  |
| 21 | 신유지
 보너스 | Column39 |  |
| 22 | 기타수수료 | Column22 |  |
| 23 | 공제계 | Column29 |  |
| 23 | 임차평가환수 | Column29 |  |
| 24 | 해약환수 | Column30 |  |
| 25 | OA환수 | Column50 |  |
| 26 | 기타수수료
 환수 | Column32 |  |
| 27 | Promotion | Column25 |  |
| 27 | 본사 | Column25 |  |
| 28 | 지사 | Column27 |  |
| 29 | FP시상 | Column28 |  |
| 30 | 지역시상 | Column26 |  |
| 31 | 지급총액 | Column41 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR104`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 월납보험료 | Column11 |  |
| 9 | 환산성적 | Column12 |  |
| 10 | 환수(부활)
 성적 | Column13 |  |
| 11 | 정산성적 | Column14 |  |
| 12 | 유지율(%)
 (2~13) | Column31 |  |
| 13 | 지표값 | Column16 |  |
| 14 | 성과효율
 지급율(%) | Column15 |  |
| 15 | 수수료부문 | Column31 |  |
| 15 | 모집성과
 수수료 | Column31 |  |
| 16 | 변액판매
 수수료 | Column32 |  |
| 17 | 계약관리
 수수료 | Column18 |  |
| 18 | 유지선지급
 수수료 | Column21 |  |
| 19 | 효율수수료 | Column20 |  |
| 20 | 탑클래스
 인센티브/
 장기제휴 | Column24 |  |
| 21 | 운영지원
 수수료 | Column22 |  |
| 22 | 비월납
 수수료 | Column33 |  |
| 23 | 사무지원
 수수료 | Column34 |  |
| 24 | 성과수수료 | Column19 |  |
| 25 | 보장성판매
 수수료 | Column23 |  |
| 26 | 모집수수료 | Column17 |  |
| 27 | 초기지원
 수수료 |  |  |
| 28 | 고능률
 수수료 | Column35 |  |
| 29 | 기타수수료 | Column36 |  |
| 30 | 지급총액 | Column37 |  |
| 31 | 공제부문 | Column28 |  |
| 31 | 당월환수 | Column28 |  |
| 32 | 임차환수 | Column30 |  |
| 33 | 기타공제 | Column29 |  |
| 34 | 공제총액 | Column38 |  |
| 35 | Promotion(전월) | Column39 |  |
| 35 | 본사 | Column39 |  |
| 36 | 지사 | Column25 |  |
| 37 | FP시상 | Column26 |  |
| 38 | 지역시상 | Column27 |  |
| 39 | 지급총액 | Column41 |  |
| 40 | 지점별
 성과수수료
 (참고용) | Column40 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR105`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 월납
 초회P | Column11 |  |
| 9 | 초년도
 환산월초 | Column12 |  |
| 10 | 환수
 환산월초 | Column13 |  |
| 11 | 부활
 환산월초 | Column18 |  |
| 12 | 초년도
 정산GA | Column14 |  |
| 13 | 유지율 | Column15 |  |
| 14 | 지표적용
 회차 | Column16 |  |
| 15 | 가감율 | Column17 |  |
| 16 | 수수료부문 | Column19 |  |
| 16 | 모집수수료 | Column19 |  |
| 17 | 유지수수료 | Column20 |  |
| 18 | 모집유지
 (계약관리) | Column21 |  |
| 19 | 모집유지
 (부활환급) | Column22 |  |
| 20 | 성과수수료 | Column23 |  |
| 21 | 보장성판매 | Column34 |  |
| 22 | Override
 수수료 | Column29 |  |
| 23 | 유지율보너스
 수수료 | Column30 |  |
| 24 | 전략상품
 지원수수료 | Column26 |  |
| 25 | 장기유지
 수수료 | Column28 |  |
| 26 | 사무실지원
 수수료 | Column25 |  |
| 27 | 연금전환
 지원비 | Column31 |  |
| 28 | 선지원
 수수료 | Column33 |  |
| 29 | 기타
 수수료 | Column32 |  |
| 30 | 공제계 | Column41 |  |
| 30 | 임차평가환수 | Column41 |  |
| 31 | 수수료환수 | Column39 |  |
| 32 | 선지원환수 | Column42 |  |
| 33 | 기타환수 | Column40 |  |
| 34 | Promotion | Column35 |  |
| 34 | 본사 | Column35 |  |
| 35 | 지사 | Column43 |  |
| 36 | 지사2 | Column37 |  |
| 37 | FP | Column36 |  |
| 38 | 지역시상 | Column38 |  |
| 39 | 지급총액 | Column50 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR106`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column13 |  |
| 7 | 신계약
 건수 | Column13 |  |
| 8 | 월납
 기준P | Column14 |  |
| 9 | 신계약
 환산성적 | Column10 |  |
| 10 | 환수(부활)
 성적 | Column11 |  |
| 11 | 정산성적 | Column12 |  |
| 12 | 13IQA | Column15 |  |
| 13 | 수수료부문 | Column16 |  |
| 13 | 성과수수료
 (300%) | Column16 |  |
| 14 | 고능률
 GA수수료 | Column25 |  |
| 15 | 우수GA
 수수료(0%) | Column26 |  |
| 16 | 계약관리
 수수료 | Column17 |  |
| 17 | GA관리수수료
 (15%) | Column18 |  |
| 18 | Override
 수수료 | Column27 |  |
| 19 | OA | Column49 |  |
| 20 | 기타수수료 | Column19 |  |
| 21 | 지급총액 | Column31 |  |
| 22 | 공제계 | Column50 |  |
| 22 | OA환수 | Column50 |  |
| 23 | 환수 | Column22 |  |
| 24 | 기타공제 | Column23 |  |
| 25 | 공제총액 | Column32 |  |
| 26 | Promotion | Column20 |  |
| 26 | 본사 | Column20 |  |
| 27 | 지사 | Column21 |  |
| 28 |  | Column29 |  |
| 28 | FP | Column29 |  |
| 29 | 총지급액 | Column41 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR107`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column15 |  |
| 7 | 신계약
 건수 | Column15 |  |
| 8 | 월납P | Column14 |  |
| 9 | 환산월초 | Column10 |  |
| 10 | 당월조정월초 | Column12 |  |
| 11 | 환수(부활)
 월초계 | Column13 |  |
| 12 | 당월FYC | Column34 |  |
| 13 | 정산월초
 (NAP) | Column11 |  |
| 14 | 수수료부문 | Column16 |  |
| 14 | 초년도FYC
 (모집) | Column16 |  |
| 15 | 초년도FYC
 (고객관리) | Column17 |  |
| 16 | 비월납
 모집수수료 | Column35 |  |
| 17 | 2차년도
 (RC) | Column18 |  |
| 18 | 생산성보너스(PDB)
 +MFA우대가산+장기제휴우대 | Column19 |  |
| 19 | 유지보너스
 (PB) | Column20 |  |
| 20 | 전략상품
 수수료 | Column24 |  |
| 21 | OA | Column49 |  |
| 22 | 기타수수료 | Column23 |  |
| 23 | 수수료총액 | Column37 |  |
| 24 | 공제계 | Column29 |  |
| 24 | 환수 | Column29 |  |
| 25 | 기타공제 | Column32 |  |
| 26 | 생산성(PDB)
 환수 | Column33 |  |
| 27 | OA환수 | Column50 |  |
| 28 | 공제총액 | Column38 |  |
| 29 | Promotion | Column21 |  |
| 29 | 본사 | Column21 |  |
| 30 | 지사 | Column22 |  |
| 31 | 지역 | Column25 |  |
| 32 | FP | Column26 |  |
| 33 | 지급총액 | Column39 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR108`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column13 |  |
| 7 |  | Column13 |  |
| 8 | 월납월초 | Column10 |  |
| 9 |  | Column12 |  |
| 10 | TP | Column11 |  |
| 11 | 유지율 | Column26 |  |
| 12 | 수수료부문 | Column14 |  |
| 12 |  | Column14 |  |
| 13 | 성과커미션 | Column18 |  |
| 14 | 오버라이딩 | Column19 |  |
| 15 | OA | Column49 |  |
| 16 | 기타수당 | Column17 |  |
| 17 | 공제계 | Column27 |  |
| 17 | 당월환수금액 | Column27 |  |
| 18 | OA
 환수 | Column50 |  |
| 19 | 기타 | Column25 |  |
| 20 | Promotion | Column20 |  |
| 20 | 본사 | Column20 |  |
| 21 | 지사 | Column22 |  |
| 22 | 지역 | Column21 |  |
| 23 | FP | Column23 |  |
| 24 | 지급총액 | Column34 |  |
|  | NO |  |  |
|  | 신계약 |  |  |
|  | 건수 |  |  |
|  | TP |  |  |
|  | (월납) |  |  |
|  | 신계약 |  |  |
|  | /유지수수료(부활) |  |  |

**`exGrd_list` (format=`ISR109`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 |  | Column10 |  |
| 8 | 월납P | Column11 |  |
| 9 |  | Column12 |  |
| 10 | 수수료부문 | Column13 |  |
| 10 |  | Column13 |  |
| 11 |  | Column14 |  |
| 12 |  | Column15 |  |
| 13 |  | Column16 |  |
| 14 |  | Column24 |  |
| 15 |  | Column19 |  |
| 16 | 비월납 | Column25 |  |
| 17 | 선지급 | Column17 |  |
| 18 | 기타수수료 | Column18 |  |
| 19 | 공제계 | Column22 |  |
| 19 | 수수료환수 | Column22 |  |
| 20 | Promotion | Column20 |  |
| 20 | 본사 | Column20 |  |
| 21 | 지사 | Column21 |  |
| 22 | 지급총액 | Column41 |  |
|  | NO |  |  |
|  | 신계약 |  |  |
|  | 건수 |  |  |
|  | 19회차 |  |  |
|  | IQA유지율 |  |  |
|  | 초년도수수료 |  |  |
|  | (FYC) |  |  |
|  | 유지수수료 |  |  |
|  | (RYC,2차년도) |  |  |
|  | 성과보너스 |  |  |
|  | (PB)(0%) |  |  |
|  | 관리수수료 |  |  |
|  | (DOC)(0%) |  |  |
|  | 사무실운영 |  |  |
|  | (OA)(0%) |  |  |
|  | 장기유지보너스 |  |  |
|  | (LTRB) |  |  |

**`exGrd_list` (format=`ISR110`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 |  | Column10 |  |
| 8 |  | Column11 |  |
| 9 |  | Column12 |  |
| 10 | 정산실적 | Column13 |  |
| 11 |  | Column24 |  |
| 12 | 1회DC | Column25 |  |
| 13 | FYC | Column26 |  |
| 14 | NFYC | Column27 |  |
| 15 | NANP | Column28 |  |
| 16 |  | Column29 |  |
| 17 |  | Column30 |  |
| 18 | 수수료부문 | Column14 |  |
| 18 | 모집수당(DC: Direct Commission) | Column14 |  |
| 18 |  | Column14 |  |
| 19 |  | Column15 |  |
| 20 | 계약수수료 | Column18 |  |
| 21 |  | Column31 |  |
| 22 | 일시납D/C | Column32 |  |
| 23 | 보너스수당(OAC: Office Allowance Commission) | Column16 |  |
| 23 | 성과수수료 | Column16 |  |
| 24 |  | Column33 |  |
| 25 |  | Column34 |  |
| 26 |  | Column35 |  |
| 27 |  | Column17 |  |
| 28 |  | Column36 |  |
| 29 |  | Column37 |  |
| 30 |  | Column38 |  |
| 31 | 공제계 | Column22 |  |
| 31 |  | Column22 |  |
| 32 |  | Column23 |  |
| 33 | Promotion | Column19 |  |
| 33 | 본사 | Column19 |  |
| 34 | 지사 | Column20 |  |
| 35 | FP | Column21 |  |
| 36 | 지급총액 | Column40 |  |
| 37 |     지점별     성과수수료  (참고용) | Column39 |  |
|  | NO |  |  |
|  | 신계약 |  |  |
|  | 건수 |  |  |
|  | 월납 |  |  |
|  | 보혐료 |  |  |
|  | 환산 |  |  |
|  | 보험료 |  |  |
|  | 일시납 |  |  |
|  | 보험료 |  |  |
|  | 13회통산 |  |  |
|  | 유지율 |  |  |
|  | 25회 통산 |  |  |
|  | 유지율 |  |  |
|  | 유지수수료 |  |  |
|  | (선지급) |  |  |
|  | 유지수수료 |  |  |
|  | (분급) |  |  |
|  | RDC |  |  |
|  | (2차년도) |  |  |
|  | 운영지원 |  |  |
|  | 수수료 |  |  |
|  | 사무실지원수수료 |  |  |
|  | (미임차) |  |  |
|  | 사무실지원수수료 |  |  |
|  | (임차) |  |  |
|  | 기타 |  |  |
|  | 수수료 |  |  |
|  | 유지율 |  |  |
|  | 보너스 |  |  |
|  | 오버라이딩 |  |  |
|  | 보너스 |  |  |
|  | 기타 |  |  |
|  | 수수료(성과) |  |  |
|  | 수수료 |  |  |
|  | 환수 |  |  |
|  | 기타 |  |  |
|  | 환수 |  |  |

**`exGrd_list` (format=`ISR111`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 월초P | Column11 |  |
| 9 | 초년도
 환산P | Column12 |  |
| 10 | 정산P | Column13 |  |
| 11 | GA정산P | Column14 |  |
| 12 | 종신
 GA정산P | Column30 |  |
| 13 | 해지차감
 정산P | Column31 |  |
| 14 | 효율가산
 정산P | Column32 |  |
| 15 | 승환환산
 상품교환
 성적변경 | Column33 |  |
| 16 | 환수환산P
 (부활환산P) | Column34 |  |
| 17 | 당월정산 | Column35 |  |
| 18 | 13회통산
 유지율 | Column15 |  |
| 19 | 수수료부문 | Column16 |  |
| 19 | 성과수수료
 /신계약커미션 | Column16 |  |
| 20 | 고능율우대 | Column36 |  |
| 21 | 분기성과수당
 수수료 | Column37 |  |
| 22 | 임차지원비
 +사무추진비 | Column29 |  |
| 23 | 지원비
 +완전판매지원비 | Column38 |  |
| 24 | 모집수수료
 월납 | Column39 |  |
| 25 | 계약관리
 수수료 | Column17 |  |
| 26 | 생산성유지율
 보너스 | Column19 |  |
| 27 | 파트너
 커미션 | Column23 |  |
| 28 | Quality
 수수료 | Column24 |  |
| 29 | 기타수수료 | Column20 |  |
| 30 | 공제계 | Column27 |  |
| 30 | 수수료공제 | Column27 |  |
| 31 | 기타공제 | Column28 |  |
| 32 | Promotion | Column21 |  |
| 32 | 본사 | Column21 |  |
| 33 | 지사 | Column18 |  |
| 34 | 지역 | Column22 |  |
| 35 | FP | Column25 |  |
| 36 | 지급총액 | Column41 |  |
| 37 | 성과수수료
 (지점단위)
 (참고용) | Column40 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR112`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 월납P | Column11 |  |
| 9 | 모집SC
 환산P | Column12 |  |
| 10 | 환수SC
 -부활SC | Column13 |  |
| 11 | 정산실적
 (NSC) | Column14 |  |
| 12 | IQA 18회
 유지율 | Column15 |  |
| 13 | 수수료부문 | Column19 |  |
| 13 | BC | Column19 |  |
| 14 | FYC
 (11/06이전계약) | Column30 |  |
| 15 | Override
 (11/06이전계약) | Column31 |  |
| 16 | PB | Column16 |  |
| 17 | OA | Column17 |  |
| 18 | PI
 (11/06이전계약) | Column32 |  |
| 19 | 장기운영PC | Column20 |  |
| 20 | 유지우대PC | Column21 |  |
| 21 | 유지우대PC
 (직전2개월) | Column22 |  |
| 22 | 기타수수료 | Column18 |  |
| 23 | 유지율
 미달점포회수 | Column23 |  |
| 24 | 공제계 | Column28 |  |
| 24 | OAP상환 | Column28 |  |
| 25 | 기타공제 | Column27 |  |
| 26 | Promotion | Column26 |  |
| 26 | 본사 | Column26 |  |
| 27 | 지사 | Column24 |  |
| 28 | FP시상 | Column25 |  |
| 29 | 지급총액 | Column34 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR113`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 월납P | Column11 |  |
| 9 | 환산보험료 | Column12 |  |
| 10 | 환수보험료 | Column13 |  |
| 11 | 정산보험료 | Column14 |  |
| 12 | 정산유지율 | Column27 |  |
| 13 | 수수료부문 | Column15 |  |
| 13 | 모집수수료 | Column15 |  |
| 14 | 계약관리
 수수료 | Column16 |  |
| 15 | 성과수수료 | Column17 |  |
| 16 | 기본수수료 | Column28 |  |
| 17 | 사무수수료 | Column18 |  |
| 18 | 업적장려수수료 | Column19 |  |
| 19 | 임차지원비 | Column20 |  |
| 20 | 기타수수료 | Column21 |  |
| 21 | 환수+공제부문 | Column25 |  |
| 21 | 환수 | Column25 |  |
| 22 | 공제 | Column26 |  |
| 23 | Promotion | Column22 |  |
| 23 | 본사 | Column22 |  |
| 24 | 지사 | Column23 |  |
| 25 | FP | Column24 |  |
| 26 | 지급총액 | Column34 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR114`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 |  | Column10 |  |
| 8 | 신계약
 월납보험료 | Column11 |  |
| 9 | NET AFYC | Column12 |  |
| 10 | 수수료부문 | Column13 |  |
| 10 | 모집수수료 | Column13 |  |
| 11 | 신계약성과수수료 | Column14 |  |
| 12 | 유지성과
 수수료 | Column15 |  |
| 13 | 계약서비스
 수수료(2차년도) | Column16 |  |
| 14 | 사무지원수수료 | Column17 |  |
| 15 | 기타수수료 | Column18 |  |
| 16 | 공제부문 | Column22 |  |
| 16 | 수수료환수 | Column22 |  |
| 17 | 기타공제 | Column23 |  |
| 18 | Promotion(전월) | Column19 |  |
| 18 | 본사 | Column19 |  |
| 19 | 지사 | Column20 |  |
| 20 |  | Column21 |  |
| 20 | FP시상 | Column21 |  |
| 21 | 지급총액 | Column41 |  |
|  | NO |  |  |
|  | 신계약 |  |  |
|  | 건수 |  |  |

**`exGrd_list` (format=`ISR115`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 |  | Column10 |  |
| 8 | 신계약보험료 | Column11 |  |
| 9 | 당월 NAFYC | Column13 |  |
| 10 |  | Column12 |  |
| 11 | 수수료부문 | Column14 |  |
| 11 | BC | Column14 |  |
| 12 | GA Incentive | Column15 |  |
| 13 | IS incentive | Column16 |  |
| 14 | PB(I,II) | Column17 |  |
| 15 | PMB | Column19 |  |
| 16 | OAB | Column22 |  |
| 17 | OA | Column23 |  |
| 18 | 기타수수료 | Column24 |  |
| 19 | 공제부문 | Column20 |  |
| 19 | 수수료환수 | Column20 |  |
| 20 | 기타공제 | Column21 |  |
| 21 | Promotion | Column25 |  |
| 21 | 본사 | Column25 |  |
| 22 | 지사 | Column26 |  |
| 23 | 지급총액 | Column34 |  |
|  | NO |  |  |
|  | 신계약 |  |  |
|  | 건수 |  |  |
|  | 3개월 평균 |  |  |
|  | Reset NAFYC |  |  |

**`exGrd_list` (format=`ISR116`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 월납환산
 보험료(CMIP) | Column11 |  |
| 9 | 신계약
 (CPC) | Column12 |  |
| 10 | 변경
 (CPC) | Column13 |  |
| 11 | 정산CPC
 (일시납외) | Column14 |  |
| 12 | 수수료부문 | Column15 |  |
| 12 | 모집수수료 | Column15 |  |
| 13 | 계약관리수수료
 (14.06 이전계약) | Column16 |  |
| 14 | 장기성과수수료
 (14.06 이전계약) | Column17 |  |
| 15 | 파트너쉽수수료
 (14.06 이전계약) | Column18 |  |
| 16 | GA생산성
 성과수수료 | Column28 |  |
| 17 | GA성과
 수수료 | Column19 |  |
| 18 | 사무지원
 수수료 | Column20 |  |
| 19 | 기타수수료 | Column21 |  |
| 20 | 공제부문 | Column26 |  |
| 20 | 수수료환수 | Column26 |  |
| 21 | 기타공제 | Column27 |  |
| 22 | Promotion | Column22 |  |
| 22 | 본사 | Column22 |  |
| 23 | 지사 | Column23 |  |
| 24 | 지역 | Column25 |  |
| 25 | FP | Column24 |  |
| 26 | 지급총액 | Column34 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR117`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 |  | Column10 |  |
| 8 | 월납P | Column11 |  |
| 9 | 환산P | Column12 |  |
| 10 |  | Column13 |  |
| 11 | 정산P | Column14 |  |
| 12 | 수수료부문 | Column15 |  |
| 12 | 효율 | Column15 |  |
| 13 | 보장성우대 | Column16 |  |
| 14 | 임차지원 | Column19 |  |
| 15 | 분급커미션 | Column21 |  |
| 16 |  | Column22 |  |
| 17 | 계약관리 | Column17 |  |
| 18 | 운영지원 | Column18 |  |
| 19 | 기타수수료 | Column20 |  |
| 20 | 공제부문 | Column26 |  |
| 20 | 수수료환수 | Column26 |  |
| 21 | 기타공제 | Column27 |  |
| 22 | 임차환수 | Column28 |  |
| 23 | Promotion | Column23 |  |
| 23 | 본사 | Column23 |  |
| 24 | 지사 | Column24 |  |
| 25 | FP | Column25 |  |
| 26 | 지급총액 | Column34 |  |
|  | NO |  |  |
|  | 신계약 |  |  |
|  | 건수 |  |  |
|  | 환수 |  |  |
|  | (부활)P |  |  |
|  | 분급커미션 |  |  |
|  | (누적분) |  |  |

**`exGrd_list` (format=`ISR118`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 |  | Column10 |  |
| 8 |  | Column11 |  |
| 9 | 신계약CANP | Column12 |  |
| 10 | 환수CANP | Column13 |  |
| 11 | 정산CANP | Column14 |  |
| 12 | 수수료부문 | Column15 |  |
| 12 |  | Column15 |  |
| 13 |  | Column16 |  |
| 14 | 생산성유지 | Column17 |  |
| 15 | 운영 | Column18 |  |
| 16 | 장기우대 | Column19 |  |
| 17 | 유지효율 | Column20 |  |
| 18 | 기타수수료 | Column21 |  |
| 19 | 공제부문 | Column26 |  |
| 19 | 수수료환수 | Column26 |  |
| 20 | 기타공제 | Column25 |  |
| 21 | Promotion | Column27 |  |
| 21 | 본사 | Column27 |  |
| 22 | 지사 | Column22 |  |
| 23 | FP | Column23 |  |
| 24 | 지역 | Column24 |  |
| 25 | 지급총액 | Column34 |  |
|  | NO |  |  |
|  | 신계약 |  |  |
|  | 건수 |  |  |
|  | 신계약 |  |  |
|  | CMIP |  |  |
|  | 모집 |  |  |
|  | (선지급) |  |  |
|  | 모집 |  |  |
|  | (분급) |  |  |

**`exGrd_list` (format=`ISR119`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 신계약
 보험료 | Column11 |  |
| 9 | 신계약
 성적 | Column12 |  |
| 10 | 환수(부활)
 성적 | Column13 |  |
| 11 | 정산성적 | Column14 |  |
| 12 | 수수료부문 | Column15 |  |
| 12 | 모집 | Column15 |  |
| 13 | 유지 | Column16 |  |
| 14 | 선지급 | Column17 |  |
| 15 | 성과 | Column18 |  |
| 16 | 보장성우대 | Column19 |  |
| 17 | 운영 | Column20 |  |
| 18 | 기타 | Column21 |  |
| 19 | 공제부문 | Column26 |  |
| 19 | 성과환수 | Column26 |  |
| 20 | 보장성우대
 환수 | Column27 |  |
| 21 | 운영수수료
 환수 | Column29 |  |
| 22 | 임차환수 | Column30 |  |
| 23 | 기타환수 | Column28 |  |
| 24 | Promotion | Column22 |  |
| 24 | 본사 | Column22 |  |
| 25 | 지사 | Column23 |  |
| 26 | FP | Column24 |  |
| 27 | 지역 | Column25 |  |
| 28 | 지급총액 | Column34 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR201`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column16 |  |
| 7 | 장기업적 | Column16 |  |
| 7 | 신규건 | Column16 |  |
| 8 | 신규보험료 | Column10 |  |
| 9 |  | Column13 |  |
| 10 |  | Column15 |  |
| 11 |  | Column37 |  |
| 12 | 초년도보험료 | Column11 |  |
| 13 | 초년도수정보험료 | Column14 |  |
| 14 | 2-13유지율(%) | Column38 |  |
| 15 | 적용회차 | Column39 |  |
| 16 | 화재일반 | Column12 |  |
| 16 | 일반 | Column12 |  |
| 17 |  | Column19 |  |
| 17 | 장기업적수수료 | Column19 |  |
| 17 | 초회성과수수료 | Column19 |  |
| 18 | 초년도성과수수료 | Column20 |  |
| 19 | 운영인센티브 | Column26 |  |
| 20 |  | Column21 |  |
| 21 | 장기유지관리수수료 | Column22 |  |
| 22 | 수금수수료 | Column29 |  |
| 23 | 장기성과부활 | Column24 |  |
| 24 |  | Column27 |  |
| 25 | 장기수금 | Column17 |  |
| 26 | FYC | Column28 |  |
| 27 | 비례수수료 | Column23 |  |
| 27 | 일반 | Column23 |  |
| 28 | 성과수수료 | Column25 |  |
| 28 | 일반 | Column25 |  |
| 29 | 기타수수료 | Column18 |  |
| 30 | 공제계 | Column35 |  |
| 30 |  | Column35 |  |
| 31 |  | Column36 |  |
| 32 | 기타공제 | Column34 |  |
| 33 | Promotion | Column30 |  |
| 33 | 본사 | Column30 |  |
| 34 | 지사 | Column32 |  |
| 35 | FP | Column33 |  |
| 36 | 지역 | Column31 |  |
| 37 | 지급총액 | Column41 |  |
| 38 |  |  |  |
| 38 |  |  |  |
| 38 |  |  |  |
|  | NO |  |  |
|  | 수수료부문 |  |  |
|  | 신규수정 |  |  |
|  | 보험료 |  |  |
|  | 유지관리 |  |  |
|  | 수정보험료 |  |  |
|  | 운영인센티브 |  |  |
|  | 기준보험료 |  |  |
|  | 13회차이후 |  |  |
|  | 성과수수료 |  |  |
|  | 운영인센티브 |  |  |
|  | 분납/부활 |  |  |
|  | 장기성과 |  |  |
|  | 환수 |  |  |
|  | 운영인센티브 |  |  |
|  | &FYC환수 |  |  |

**`exGrd_list` (format=`ISR202`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 장기신규분 | Column10 |  |
| 7 | 신계약건수 | Column10 |  |
| 8 | 신규보험료 | Column11 |  |
| 9 | 수정보험료 | Column12 |  |
| 10 | 장기계속분 | Column13 |  |
| 10 | 보험료 | Column13 |  |
| 11 | 수정보험료 | Column14 |  |
| 12 | 일반 | Column15 |  |
| 13 | 수수료부문 | Column21 |  |
| 13 | 성과수수료 | Column21 |  |
| 13 | GA장기성과
 (-환수성과) | Column21 |  |
| 14 | GA유지성과 | Column24 |  |
| 15 | GA운영인센티브
 (0%) | Column32 |  |
| 16 | 일반성과 | Column22 |  |
| 17 | 성과소득합계 | Column33 |  |
| 18 | 비례수수료 | Column16 |  |
| 18 | 초회 | Column16 |  |
| 19 | 계약관리 | Column17 |  |
| 20 | 유지관리 | Column18 |  |
| 21 | 수금관리 | Column25 |  |
| 22 | 저축유지 | Column26 |  |
| 23 | 일반보험 | Column34 |  |
| 24 | 퇴직보험 | Column19 |  |
| 25 | 지급입력비례 | Column20 |  |
| 26 | 비례소득합계 | Column35 |  |
| 27 | 기타수수료 | Column23 |  |
| 28 | 공제계 | Column31 |  |
| 29 | Promotion | Column27 |  |
| 29 | 본사 | Column27 |  |
| 30 | 지사
 (200%) | Column36 |  |
| 31 | 지사2
 (0%) | Column29 |  |
| 32 | FP시상 | Column30 |  |
| 33 | 지역시상 | Column28 |  |
| 34 | 지급총액 | Column41 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR203`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column14 |  |
| 7 | 장기신규분 | Column14 |  |
| 7 | 신계약건수 | Column14 |  |
| 8 | 장기계속분 | Column26 |  |
| 8 |  | Column26 |  |
| 9 |  | Column11 |  |
| 10 |  | Column10 |  |
| 11 |  | Column28 |  |
| 12 | 자동차+일반 | Column13 |  |
| 12 | 자동차 | Column13 |  |
| 13 | 일반 | Column12 |  |
| 14 | 수수료부문 | Column16 |  |
| 14 | 성과수수료 | Column16 |  |
| 14 | 초회성과 | Column16 |  |
| 15 | 비례수수료 | Column24 |  |
| 15 | 모집수수료 | Column24 |  |
| 16 | 유지수수료 | Column25 |  |
| 17 | 수금수수료 | Column15 |  |
| 18 | 환수+부활 | Column23 |  |
| 19 | 자동차+일반 | Column17 |  |
| 19 | 자동차 | Column17 |  |
| 20 | 일반 | Column18 |  |
| 21 | 기타수수료 | Column20 |  |
| 22 | 시책및시상 | Column19 |  |
| 22 | 본사 | Column19 |  |
| 23 | 지사 | Column22 |  |
| 24 | FP | Column27 |  |
| 25 | 지역 | Column21 |  |
| 26 | 지급총액 | Column34 |  |
|  | NO |  |  |
|  | 초회월납 |  |  |
|  | 환산보험료 |  |  |
|  | 초회 |  |  |
|  | 수정보험료 |  |  |
|  | 유지+수금 |  |  |
|  | 영수보험료 |  |  |
|  | 유지+수금 |  |  |
|  | 수정보험료 |  |  |

**`exGrd_list` (format=`ISR204`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column12 |  |
| 7 | 장기건수 | Column12 |  |
| 8 | 장기보험료 | Column13 |  |
| 9 | 장기
 신규수정P | Column14 |  |
| 10 | 일반건수 | Column10 |  |
| 11 | 일반보험료 | Column11 |  |
| 12 | 전월성과 | Column15 |  |
| 12 | 일반수수료 | Column15 |  |
| 13 | 장기수수료 | Column16 |  |
| 14 | Promotion | Column17 |  |
| 14 | 본사 | Column17 |  |
| 15 | 지사 | Column18 |  |
| 16 | FP | Column20 |  |
| 17 | 지역 | Column19 |  |
| 18 | 지급총액 | Column41 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR205`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column11 |  |
| 7 | 신규건 | Column11 |  |
| 8 | 신계약영수계 | Column32 |  |
| 9 | 장기영수계 | Column10 |  |
| 10 | 장기신규
 수정P | Column12 |  |
| 11 | 회차별
 미유지 | Column13 |  |
| 12 | 신규회차별
 정산수정P | Column14 |  |
| 13 | 일반모집
 영수P | Column15 |  |
| 14 | 통산
 유지율(%) | Column33 |  |
| 15 | 수수료부문 | Column20 |  |
| 15 | 전월성과 | Column20 |  |
| 15 | 장기신계약 | Column20 |  |
| 16 | 회차별부활 | Column23 |  |
| 17 | 회차별환수 | Column31 |  |
| 18 | 오버라이딩 | Column34 |  |
| 19 | 비례 | Column16 |  |
| 19 | 장기모집 | Column16 |  |
| 20 | 영업관리수수료 | Column35 |  |
| 21 | 유지인센티브 | Column22 |  |
| 22 | 장기
 계약관리 | Column17 |  |
| 23 | 장기수금 | Column18 |  |
| 24 | 갱신
 유지보수 | Column25 |  |
| 25 | 자보모집 | Column36 |  |
| 26 | 일반모집+성과 | Column19 |  |
| 27 | 기타수수료 | Column24 |  |
| 28 | 공제부문 | Column30 |  |
| 28 | 기타공제 | Column30 |  |
| 29 | Promotion | Column26 |  |
| 29 | 본사 | Column26 |  |
| 30 | 지사 | Column28 |  |
| 31 | FP | Column29 |  |
| 32 | 지역 | Column27 |  |
| 33 | 지급총액 | Column37 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR206`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column15 |  |
| 7 | 신계약건수 | Column15 |  |
| 8 | 월초보험료 | Column10 |  |
| 9 |  | Column11 |  |
| 10 |  | Column12 |  |
| 11 |  | Column13 |  |
| 12 | 일반보험료 | Column14 |  |
| 13 | 수수료부문 | Column16 |  |
| 13 | 장기모집 | Column16 |  |
| 14 | 장기계약관리 | Column17 |  |
| 15 | 장기고객관리 | Column18 |  |
| 16 |  | Column28 |  |
| 17 |  | Column29 |  |
| 18 |  | Column30 |  |
| 19 |  | Column23 |  |
| 20 |  | Column19 |  |
| 21 |  | Column22 |  |
| 22 | 공제계 | Column27 |  |
| 23 | Promotion(말일지급) | Column24 |  |
| 23 | 본사 | Column24 |  |
| 24 | 지사 | Column20 |  |
| 25 | FP | Column25 |  |
| 26 | 지역 | Column21 |  |
| 27 | 지급총액 | Column34 |  |
|  | NO |  |  |
|  | 월초 |  |  |
|  | 환산실적 |  |  |
|  | 초년도 |  |  |
|  | 환산실적 |  |  |
|  | 2차년도 |  |  |
|  | 수금보험료 |  |  |
|  | 장기계속보험료 |  |  |
|  | 성과수수료 |  |  |
|  | 장기효율 |  |  |
|  | 성과수수료 |  |  |
|  | 영업관리 |  |  |
|  | 수수료 |  |  |
|  | 일반모집 |  |  |
|  | 수수료 |  |  |
|  | 일반성과 |  |  |
|  | 수수료 |  |  |
|  | 부활 |  |  |
|  | 기타수수료 |  |  |

**`exGrd_list` (format=`ISR207`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 장기 신규분 업적 | Column10 |  |
| 7 | 신규예약건수 | Column10 |  |
| 8 | 신규보험료 | Column11 |  |
| 9 | 신규
 수정보험료 | Column12 |  |
| 10 | 장기계속
 보험료
 (연금포함) | Column13 |  |
| 11 | 일반 | Column14 |  |
| 12 | 수수료부문 | Column15 |  |
| 12 | 성과수수료 | Column15 |  |
| 12 | 장기성과 | Column15 |  |
| 13 | 일반성과 | Column16 |  |
| 14 | 비례소득수수료 | Column17 |  |
| 14 | 장기(초회) | Column17 |  |
| 15 | 초년도 | Column18 |  |
| 16 | 2차년이후 | Column19 |  |
| 17 | 일반 | Column20 |  |
| 18 | 기타수수료 | Column21 |  |
| 19 | 공제합계 | Column27 |  |
| 20 | Promotion | Column22 |  |
| 20 | 본사 | Column22 |  |
| 21 | 지사 | Column23 |  |
| 22 | 지사2 | Column24 |  |
| 23 | FP시상 | Column25 |  |
| 24 | 지역시상 | Column26 |  |
| 25 | 지급총액 | Column31 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR208`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column13 |  |
| 7 | 장기신규분(연금포함) | Column13 |  |
| 7 | 신계약건수 | Column13 |  |
| 8 |  | Column14 |  |
| 9 |  | Column10 |  |
| 10 | 장기계속부문 | Column15 |  |
| 10 | 장기계속월납P | Column15 |  |
| 11 | 장기계속수정P | Column11 |  |
| 12 | 자동차+일반 | Column12 |  |
| 12 | 일반 | Column12 |  |
| 13 | 수수료부문 | Column19 |  |
| 13 | 성과수수료 | Column19 |  |
| 13 | 장기성과 | Column19 |  |
| 14 | 비례소득수수료 | Column26 |  |
| 14 |  | Column26 |  |
| 15 |  | Column16 |  |
| 16 |  | Column17 |  |
| 17 |  | Column27 |  |
| 18 | 실손계약관리 | Column21 |  |
| 19 | 일반보험 | Column18 |  |
| 20 | 일반성과 | Column20 |  |
| 21 | 기타수수료 | Column28 |  |
| 22 | Promotion | Column22 |  |
| 22 | 본사 | Column22 |  |
| 23 | 지사 | Column23 |  |
| 24 | FP | Column24 |  |
| 25 | 지역 | Column25 |  |
| 26 | 지급총액 | Column41 |  |
|  | NO |  |  |
|  | 장기(연금) |  |  |
|  | 신규월납 |  |  |
|  | 장기(연금) |  |  |
|  | 신규수정P |  |  |
|  | 장기모집 |  |  |
|  | (연금포함) |  |  |
|  | 장기계약관리 |  |  |
|  | (연금포함) |  |  |
|  | 장기고객관리 |  |  |
|  | (연금포함) |  |  |
|  | 장기유지보수 |  |  |
|  | (연금포함) |  |  |

**`exGrd_list` (format=`ISR209`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column24 |  |
| 7 | 장기신규분(연금포함) | Column24 |  |
| 7 | 신계약건수 | Column24 |  |
| 8 | 보험료 | Column11 |  |
| 9 | 수정보험료 | Column13 |  |
| 10 | 장기계속부문 | Column12 |  |
| 10 | 보험료 | Column12 |  |
| 11 | 수정보험료 | Column25 |  |
| 12 | 자동차+일반 | Column26 |  |
| 12 | 자동차 | Column26 |  |
| 13 | 일반 | Column10 |  |
| 14 | 수수료부문 | Column17 |  |
| 14 | 성과수수료 | Column17 |  |
| 14 | 장기신규성과 | Column17 |  |
| 15 | 장려수수료 | Column27 |  |
| 16 | 장기/연금
 계속부분성과 | Column19 |  |
| 17 | 비례소득수수료 | Column15 |  |
| 17 | 장기유지 | Column15 |  |
| 18 | 장기수금 | Column16 |  |
| 19 | 자동차+일반 | Column14 |  |
| 19 | 일반 | Column14 |  |
| 20 | 기타수수료 | Column18 |  |
| 21 | 공제부문 | Column23 |  |
| 21 | 기타공제 | Column23 |  |
| 22 | Promotion | Column28 |  |
| 22 | 본사 | Column28 |  |
| 23 | 지사 | Column20 |  |
| 24 | FP시상 | Column21 |  |
| 25 | 기타사상 | Column22 |  |
| 26 | 지급총액 | Column41 |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR210`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column14 |  |
| 7 | 장기 신규분 업적 | Column14 |  |
| 7 | 신계약건수 | Column14 |  |
| 8 | 납입보험료 | Column15 |  |
| 9 |  | Column16 |  |
| 10 | 장기 계속분 업적 | Column17 |  |
| 10 | 보험료 | Column17 |  |
| 11 | 수정보험료 | Column18 |  |
| 12 | 자동차+일반 | Column31 |  |
| 12 | 자동차 | Column31 |  |
| 13 | 일반 | Column19 |  |
| 14 | 수수료부문 | Column10 |  |
| 14 | 장기신규분 | Column10 |  |
| 14 | 장기(초회) | Column10 |  |
| 15 | 정기계속분 | Column11 |  |
| 15 | 초년도비례 | Column11 |  |
| 16 | 2차년비례이후 | Column12 |  |
| 17 | 자동차+일반 | Column33 |  |
| 17 | 자동차 | Column33 |  |
| 18 | 일반 | Column20 |  |
| 19 | 추가보장(보장성) | Column22 |  |
| 20 | 장기수금성과 | Column24 |  |
| 21 | 퇴직연금 | Column26 |  |
| 22 | 일반생산성과 | Column27 |  |
| 23 | 기타수수료 | Column32 |  |
| 24 | Promotion | Column29 |  |
| 24 | 본사 | Column29 |  |
| 25 | 지사 | Column23 |  |
| 26 | FP 시상 | Column25 |  |
| 27 | 지역 시상 | Column28 |  |
| 28 | 기타공제 | Column30 |  |
| 29 | 지급총액 | Column34 |  |
|  | NO |  |  |
|  | 월납환산 |  |  |
|  | 수정보험료 |  |  |

**`exGrd_list` (format=`ISR211`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지역본부 | Column2 |  |
| 2 | 관리지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 업적부문 | Column10 |  |
| 4 | 신계건수 | Column10 |  |
| 5 | 월초보험료 | Column11 |  |
| 6 |  | Column12 |  |
| 7 |  | Column13 |  |
| 8 |  | Column14 |  |
| 9 |  | Column15 |  |
| 10 | 수수료부문 | Column16 |  |
| 10 | 성과수수료 | Column16 |  |
| 11 | 유지수수료 | Column17 |  |
| 12 |  | Column18 |  |
| 13 | 수금수수료 | Column19 |  |
| 14 |  | Column20 |  |
| 15 | 환수계 | Column21 |  |
| 16 | Promotion(29일지급예정) | Column22 |  |
| 16 | 본사 | Column22 |  |
| 17 | 지사 | Column23 |  |
| 18 | 지급총액 | Column24 |  |
|  | NO |  |  |
|  | 초회 |  |  |
|  | 수정보험료 |  |  |
|  | 초년도 |  |  |
|  | 수정보험료 |  |  |
|  | 자동차 |  |  |
|  | 보험료 |  |  |
|  | 환수환산 |  |  |
|  | 보험료 |  |  |
|  | 계약유지 |  |  |
|  | 수수료 |  |  |
|  | 자동차 |  |  |
|  | 수수료 |  |  |

**`exGrd_list` (format=`ISR212`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계건수 | Column10 |  |
| 8 | 신규보험료 | Column11 |  |
| 9 |  | Column12 |  |
| 10 |  | Column13 |  |
| 11 |  | Column14 |  |
| 12 | 장기 | Column15 |  |
| 13 | 일반 | Column16 |  |
| 14 | 수수료부문 | Column17 |  |
| 14 | 비례수수료 | Column17 |  |
| 14 | 모집 | Column17 |  |
| 15 | 계약관리 | Column18 |  |
| 16 | 유지 | Column19 |  |
| 17 | 선지급유지 | Column20 |  |
| 18 | 수금 | Column21 |  |
| 19 | 일반(모집) | Column22 |  |
| 20 | 성과수수료 | Column23 |  |
| 20 | 장기성과 | Column23 |  |
| 21 | 일반성과 | Column24 |  |
| 22 | 유지성과 | Column25 |  |
| 23 | 기타수수료 | Column26 |  |
| 24 | 공제부문 | Column27 |  |
| 24 | 수수료환수 | Column27 |  |
| 25 | 기타공제 | Column28 |  |
| 26 | Promotion | Column29 |  |
| 26 | 본사 | Column29 |  |
| 27 | 지사 | Column30 |  |
| 28 | 지역 | Column31 |  |
| 29 | FP | Column32 |  |
| 30 | 지급총액 | Column41 |  |
|  | NO |  |  |
|  | 신계약 |  |  |
|  | CPC |  |  |
|  | 변경 |  |  |
|  | CPC |  |  |
|  | 정산 |  |  |
|  | CPC |  |  |

**`exGrd_list` (format=`ISR120`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 신규
 보험료 | Column11 |  |
| 9 | 신계약
 (PC) | Column12 |  |
| 10 | 변경
 (LPC+RPC) | Column21 |  |
| 11 | 정산
 (NPC) | Column13 |  |
| 12 | 수수료부문 | Column15 |  |
| 12 | GC | Column15 |  |
| 13 | P&P Bonus | Column14 |  |
| 14 | OA | Column22 |  |
| 15 | 기타수수료 | Column16 |  |
| 16 | 공제부문 | Column20 |  |
| 16 | 임대지원환수 | Column20 |  |
| 17 | 기타공제 |  |  |
| 18 | 프로모션 |  |  |
| 18 | 본사 |  |  |
| 19 | 지사 | Column17 |  |
| 20 | FP | Column18 |  |
| 21 | 지역 | Column19 |  |
| 22 | 지급총액 | Column34 |  |
|  | NO |  |  |

**`exGrd_list` (format=`CAR`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 수수료부문 | Column10 |  |
| 7 | KB손보 | Column10 |  |
| 8 | 메리츠화재 | Column11 |  |
| 9 | 롯데손보 | Column12 |  |
| 10 | 흥국화재 | Column13 |  |
| 11 | 삼성화재 | Column14 |  |
| 12 | 현대해상 | Column15 |  |
| 13 | 동부화재 | Column16 |  |
| 14 | MG손보 | Column17 |  |
| 15 | 한화손보 | Column18 |  |
| 16 | 정산수수료 | Column19 |  |
| 17 | 공제계 |  |  |
| 18 | 지급총액 | Column34 |  |
| 19 | 3.3%
 원천징수 | Column35 |  |
| 20 | 실지급액 |  |  |
|  | NO |  |  |

**`exGrd_list` (format=`ISR121`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | Column2 |  |
| 2 | 지사 |  |  |
| 3 | 지점 | Column6 |  |
| 4 | 팀 | Column8 |  |
| 5 | FP | Column90 |  |
| 5 | 사번 | Column90 |  |
| 6 | 성명 | Column91 |  |
| 7 | 업적부문 | Column10 |  |
| 7 | 신계약
 건수 | Column10 |  |
| 8 | 신계약
 월납보험료 | Column11 |  |
| 9 | 환산P | Column12 |  |
| 10 | 정산P | Column13 |  |
| 11 | 수수료부문 | Column17 |  |
| 11 | 모집 | Column17 |  |
| 12 | 유지 | Column24 |  |
| 13 | 성과 | Column18 |  |
| 14 | OA | Column49 |  |
| 15 | 기타수수료 | Column19 |  |
| 16 | 공제부문 | Column34 |  |
| 16 | 커미션환수 | Column34 |  |
| 17 | OA환수 | Column50 |  |
| 18 | 프로모션 |  |  |
| 18 | 본사 |  |  |
| 19 | 지사 | Column20 |  |
| 20 | FP | Column21 |  |
| 21 | 지역 | Column22 |  |
| 22 | 지급총액 | Column41 |  |
|  | NO |  |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **지급율예시표** → `div_search_Button00_onclick`
- `Button01`: **..** → `div_search_Button01_onclick`
- `Button02`: **엑셀2** → `div_search_Button02_onclick`
- `btn_01`: **지점계포함 지점명세서** → `fn_btnPrint`
- `btn_02`: **개별 명세서** → `fn_btnPrint`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (8)

- **[business]** `ds_list.rowcount == 0` → 출력할 명세서가 없습니다.
- **[required]** `Base.isEmpty(sinsure)` → 보험사를 선택하세요.
- **[business]** `sSort != 2` → 리스트에서 소속 지사를 선택하세요.
- **[business]** `sCD_DEPT != sCD_JISA` → 해당 소속 지사 내역만 출력가능합니다.
- **[range]** `sSort > 3` → 리스트에서 점포를 선택하세요.
- **[business]** `gv_orgAuthCode !='05'` → 해당 소속 내역만 출력가능합니다.
- **[business]** `sCD_JISA != fv_jisaCd` → 해당 소속 내역만 출력가능합니다.
- **[business]** `sCD_DEPT != fv_jijumCd` → 해당 소속 지점 내역만 출력가능합니다.
