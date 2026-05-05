# Company\FSSOffSiteSurveillancePlannerReport.xfdl

## API Calls (2)

**1. line 129** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input1
- outDatasets: ds_list=ds_output

**2. line 188** — callback: `fn_afterGenerate`
- inDatasets: ds_input=ds_input:U

## DTOs (Datasets)

### `ds_input` (3 cols)

| Column | Type | Size |
|---|---|---|
| 평가년도 | STRING | 255 |
| 분기 | STRING | 255 |
| 등록사원코드 | STRING | 255 |

### `ds_input1` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 년도 | STRING | 255 |
| 분기 | STRING | 255 |
| 탭 | STRING | 255 |

### `ds_list` (38 cols)

| Column | Type | Size |
|---|---|---|
| 년도 | STRING | 256 |
| 분기 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 256 |
| 개설월 | STRING | 256 |
| 점포구분 | STRING | 256 |
| 개설차월 | STRING | 256 |
| 등록설계사수1 | STRING | 256 |
| 등록설계사수2 | STRING | 256 |
| 등록설계사수3 | BIGDECIMAL | 256 |
| 등록설계사수계 | BIGDECIMAL | 256 |
| 직전3개월비가동설계사수1 | BIGDECIMAL | 256 |
| 직전3개월비가동설계사수2 | BIGDECIMAL | 256 |
| 직전3개월비가동설계사수3 | BIGDECIMAL | 256 |
| 직전3개월비가동설계사수계 | BIGDECIMAL | 256 |
| 설계사비가동율 | BIGDECIMAL | 256 |
| 전월말기준비가동설계사수1 | BIGDECIMAL | 256 |
| 전월말기준비가동설계사수2 | BIGDECIMAL | 256 |
| 전월말기준비가동설계사수3 | BIGDECIMAL | 256 |
| 전월말기준비가동설계사수계 | BIGDECIMAL | 256 |
| 가동전환설계사수1 | BIGDECIMAL | 256 |
| 가동전환설계사수2 | BIGDECIMAL | 256 |
| 가동전환설계사수3 | BIGDECIMAL | 256 |
| 가동전환설계사수계 | BIGDECIMAL | 256 |
| 비가동설계사전환율 | BIGDECIMAL | 256 |
| 전년동월등록설계사수1 | BIGDECIMAL | 256 |
| 전년동월등록설계사수2 | BIGDECIMAL | 256 |
| 전년동월등록설계사수3 | BIGDECIMAL | 256 |
| 전년동월등록설계사수계 | BIGDECIMAL | 256 |
| 등록유지설계사수1 | BIGDECIMAL | 256 |
| 등록유지설계사수2 | BIGDECIMAL | 256 |
| 등록유지설계사수3 | BIGDECIMAL | 256 |
| 등록유지설계사수계 | BIGDECIMAL | 256 |
| 13회차설계사등록유지율 | BIGDECIMAL | 256 |

### `ds_list01` (57 cols)

| Column | Type | Size |
|---|---|---|
| EVAL_YYYY | STRING | 256 |
| QUARTER | STRING | 256 |
| CD_REGION | STRING | 256 |
| NM_REGION | STRING | 256 |
| CD_DIVISION | STRING | 256 |
| NM_DIVISION | STRING | 256 |
| CD_BRANCH | STRING | 256 |
| NM_BRANCH | STRING | 256 |
| DT_BIRTH | STRING | 256 |
| BR_GUBUN | STRING | 256 |
| SALES_MON | STRING | 256 |
| EVAL_MON | STRING | 256 |
| ROW_NUM | STRING | 256 |
| B_MON1 | STRING | 256 |
| B_MON2 | STRING | 256 |
| B_MON3 | STRING | 256 |
| B_AVER | STRING | 256 |
| U_MON1 | STRING | 256 |
| U_MON2 | STRING | 256 |
| U_MON3 | STRING | 256 |
| U_AVER | STRING | 256 |
| M_MON1 | STRING | 256 |
| M_MON2 | STRING | 256 |
| M_MON3 | STRING | 256 |
| M_AVER | STRING | 256 |
| S_MON1 | STRING | 256 |
| S_MON2 | STRING | 256 |
| S_MON3 | STRING | 256 |
| S_AVER | STRING | 256 |
| C_MON1 | STRING | 256 |
| C_MON2 | STRING | 256 |
| C_MON3 | STRING | 256 |
| C_AVER | STRING | 256 |
| U_RAT1 | STRING | 256 |
| U_RAT2 | STRING | 256 |
| U_RAT3 | STRING | 256 |
| U_RATA | STRING | 256 |
| N_CNT1 | STRING | 256 |
| N_CNT2 | STRING | 256 |
| N_CNT3 | STRING | 256 |
| N_CNTTOT | STRING | 256 |
| B_CNT1 | STRING | 256 |
| B_CNT2 | STRING | 256 |
| B_CNT3 | STRING | 256 |
| B_CNTTOT | STRING | 256 |
| BN_RATE | STRING | 256 |
| CUR_GRADE | STRING | 256 |
| EVAL_U | STRING | 256 |
| EVAL_M | STRING | 256 |
| EVAL_S | STRING | 256 |
| EVAL_R | STRING | 256 |
| EVAL_SCORE | STRING | 256 |
| YN_ACHIEVE | STRING | 256 |
| EVAL_GRADE | STRING | 256 |
| SAL_GRADE | STRING | 256 |
| MON_GRADE | STRING | 256 |
| APY_GRADE | STRING | 256 |

### `ds_listYear` (37 cols)

| Column | Type | Size |
|---|---|---|
| EVAL_YYYY | STRING | 256 |
| CD_REGION | STRING | 256 |
| NM_REGION | STRING | 256 |
| CD_DIVISION | STRING | 256 |
| NM_DIVISION | STRING | 256 |
| B_QUARTER1 | STRING | 256 |
| B_QUARTER2 | STRING | 256 |
| B_QUARTER3 | STRING | 256 |
| B_QUARTER4 | STRING | 256 |
| U_QUARTER1 | STRING | 256 |
| U_QUARTER2 | STRING | 256 |
| U_QUARTER3 | STRING | 256 |
| U_QUARTER4 | STRING | 256 |
| M_QUARTER1 | STRING | 256 |
| M_QUARTER2 | STRING | 256 |
| M_QUARTER3 | STRING | 256 |
| M_QUARTER4 | STRING | 256 |
| S_QUARTER1 | STRING | 256 |
| S_QUARTER2 | STRING | 256 |
| S_QUARTER3 | STRING | 256 |
| S_QUARTER4 | STRING | 256 |
| C_QUARTER1 | STRING | 256 |
| C_QUARTER2 | STRING | 256 |
| C_QUARTER3 | STRING | 256 |
| C_QUARTER4 | STRING | 256 |
| R_QUARTER1 | STRING | 256 |
| R_QUARTER2 | STRING | 256 |
| R_QUARTER3 | STRING | 256 |
| R_QUARTER4 | STRING | 256 |
| Y_QUARTER1 | STRING | 256 |
| Y_QUARTER2 | STRING | 256 |
| Y_QUARTER3 | STRING | 256 |
| Y_QUARTER4 | STRING | 256 |
| GRADE1 | STRING | 256 |
| GRADE2 | STRING | 256 |
| GRADE3 | STRING | 256 |
| GRADE4 | STRING | 256 |

## UI Components

### Labels (9)
- `stc_40`: 15
- `st_STitle`: 상시감시지표 설계사
- `stc_00`: 3
- `sta_dept`: 평가년도
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 분기 | 분기 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지사 | 지사명 |  |
| 4 | 지점 | 지점명 |  |
| 5 | 개설월
 (승인월) | 개설월 | yyyy-MM |
| 6 | 점포
 구분 | 점포구분 |  |
| 7 | 개설
 차월 | 개설차월 |  |
| 8 | 설계사 비가동율 | 등록설계사수1 |  |
| 8 | 등록 설계사 수 | 등록설계사수1 |  |
| 8 | M월 | 등록설계사수1 |  |
| 9 | M+1월 | 등록설계사수2 |  |
| 10 | M+2월 | 등록설계사수3 |  |
| 11 | 계 | 등록설계사수계 |  |
| 12 | 비가동 설계사 수 | 직전3개월비가동설계사수1 |  |
| 12 | M월 | 직전3개월비가동설계사수1 |  |
| 13 | M+1월 | 직전3개월비가동설계사수2 |  |
| 14 | M+2월 | 직전3개월비가동설계사수3 |  |
| 15 | 계 | 직전3개월비가동설계사수계 |  |
| 16 | 율(%) | 설계사비가동율 | 0.00 |
| 17 | 비가동 설계사 전환율 | 전월말기준비가동설계사수1 |  |
| 17 | 비가동 설계사 수 | 전월말기준비가동설계사수1 |  |
| 17 | M월 | 전월말기준비가동설계사수1 |  |
| 18 | M+1월 | 전월말기준비가동설계사수2 |  |
| 19 | M+2월 | 전월말기준비가동설계사수3 |  |
| 20 | 계 | 전월말기준비가동설계사수계 |  |
| 21 | 가동전환 설계사 수 | 가동전환설계사수1 |  |
| 21 | M월 | 가동전환설계사수1 |  |
| 22 | M+1월 | 가동전환설계사수2 |  |
| 23 | M+2월 | 가동전환설계사수3 |  |
| 24 | 계 | 가동전환설계사수계 |  |
| 25 | 율(%) | 비가동설계사전환율 | 0.00 |
| 26 | 13회차 설계사 등록유지율 | 전년동월등록설계사수1 |  |
| 26 | 전년동월 등록한 설계사 수 | 전년동월등록설계사수1 |  |
| 26 | 전년
 M월 | 전년동월등록설계사수1 |  |
| 27 | 전년
 M+1월 | 전년동월등록설계사수2 |  |
| 28 | 전년
 M+2월 | 전년동월등록설계사수3 |  |
| 29 | 계 | 전년동월등록설계사수계 |  |
| 30 | 등록유지 설계사 수 | 등록설계사수1 |  |
| 30 | M월 | 등록설계사수1 |  |
| 31 | M+1월 | 등록설계사수2 |  |
| 32 | M+2월 | 등록설계사수3 |  |
| 33 | 계 | 가동전환설계사수계 |  |
| 34 | 율(%) | 13회차설계사등록유지율 | 0.00 |
|  | 년도 | 년도 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Btn_Batch`: ** 자료생성** → `fn_Generate`

### Popups (1)
- `pdp_commonBtn`: url=``
