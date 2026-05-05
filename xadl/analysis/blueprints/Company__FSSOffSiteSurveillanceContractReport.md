# Company\FSSOffSiteSurveillanceContractReport.xfdl

## API Calls (2)

**1. line 135** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input1
- outDatasets: ds_list=ds_output

**2. line 194** — callback: `fn_afterGenerate`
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

### `ds_list` (40 cols)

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
| 직전분기신계약건수1 | STRING | 256 |
| 직전분기신계약건수2 | STRING | 256 |
| 직전분기신계약건수3 | BIGDECIMAL | 256 |
| 직전분기신계약건수계 | BIGDECIMAL | 256 |
| 조기해지건수1 | BIGDECIMAL | 256 |
| 조기해지건수2 | BIGDECIMAL | 256 |
| 조기해지건수3 | BIGDECIMAL | 256 |
| 조기해지건수계 | BIGDECIMAL | 256 |
| 조기해지율 | BIGDECIMAL | 256 |
| 청약철회건수1 | BIGDECIMAL | 256 |
| 청약철회건수2 | BIGDECIMAL | 256 |
| 청약철회건수3 | BIGDECIMAL | 256 |
| 청약철회건수계 | BIGDECIMAL | 256 |
| 청약철회율 | BIGDECIMAL | 256 |
| 직전24개월평균신계약건수 | BIGDECIMAL | 256 |
| 모집관련민원건수1 | BIGDECIMAL | 256 |
| 모집관련민원건수2 | BIGDECIMAL | 256 |
| 모집관련민원건수3 | BIGDECIMAL | 256 |
| 모집관련민원건수계 | BIGDECIMAL | 256 |
| 모집민원발생율 | BIGDECIMAL | 256 |
| 14개월전신계약건수1 | BIGDECIMAL | 256 |
| 14개월전신계약건수2 | BIGDECIMAL | 256 |
| 14개월전신계약건수3 | BIGDECIMAL | 256 |
| 14개월전신계약건수계 | BIGDECIMAL | 256 |
| 14회차해지계약건수1 | BIGDECIMAL | 256 |
| 14회차해지계약건수2 | BIGDECIMAL | 256 |
| 14회차해지계약건수3 | BIGDECIMAL | 256 |
| 14회차해지계약건수계 | BIGDECIMAL | 256 |
| 14회차계약해지율 | BIGDECIMAL | 256 |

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
- `st_STitle`: 상시감시지표 보험모집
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
| 8 | 조기해지율 | 직전분기신계약건수1 |  |
| 8 | 신계약 건수(직전분기) | 직전분기신계약건수1 |  |
| 8 | M-3월 | 직전분기신계약건수1 |  |
| 9 | M-2월 | 직전분기신계약건수2 |  |
| 10 | M-1월 | 직전분기신계약건수3 |  |
| 11 | 계 | 직전분기신계약건수계 |  |
| 12 | 조기해지 건수 | 조기해지건수1 |  |
| 12 | M월 | 조기해지건수1 |  |
| 13 | M+1월 | 조기해지건수2 |  |
| 14 | M+2월 | 조기해지건수3 |  |
| 15 | 계 | 조기해지건수계 |  |
| 16 | 율(%) | 조기해지율 | 0.00 |
| 17 | 청약철회율 | 청약철회건수1 |  |
| 17 | 청약철회 건수 | 청약철회건수1 |  |
| 17 | M월 | 청약철회건수1 |  |
| 18 | M+1월 | 청약철회건수2 |  |
| 19 | M+2월 | 청약철회건수3 |  |
| 20 | 계 | 청약철회건수계 |  |
| 21 | 율(%) | 청약철회율 | 0.00 |
| 22 | 모집민원발생율 | 직전24개월평균신계약건수 |  |
| 22 | 직전24개월평균
 신계약건수 | 직전24개월평균신계약건수 |  |
| 22 | 분기말기준 | 직전24개월평균신계약건수 |  |
| 23 | 모집관련민원건수 | 모집관련민원건수1 |  |
| 23 | M월 | 모집관련민원건수1 |  |
| 24 | M+1월 | 모집관련민원건수2 |  |
| 25 | M+2월 | 모집관련민원건수3 |  |
| 26 | 계 | 모집관련민원건수계 |  |
| 27 | 율(%) | 모집민원발생율 | 0.00 |
| 28 | 14회차 계약해지율 | 14개월전신계약건수1 |  |
| 28 | 14개월전 해당월
 신계약 건수 | 14개월전신계약건수1 |  |
| 28 | M-16월 | 14개월전신계약건수1 |  |
| 29 | M-15월 | 14개월전신계약건수2 |  |
| 30 | M-14월 | 14개월전신계약건수3 |  |
| 31 | 계 | 14개월전신계약건수계 |  |
| 32 | 14회차 해지계약 건수 | 14회차해지계약건수1 |  |
| 32 | M월 | 14회차해지계약건수1 |  |
| 33 | M+1월 | 14회차해지계약건수2 |  |
| 34 | M+2월 | 14회차해지계약건수3 |  |
| 35 | 계 | 14회차해지계약건수계 |  |
| 36 | 율(%) | 14회차계약해지율 | 0.00 |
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
