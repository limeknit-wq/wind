# Pay\CommissionNetGainYear.xfdl

## API Calls (2)

**1. line 51** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" 업적년월="+sYYMM`
- outDatasets: ds_list=ds_output_s

**2. line 151** — callback: `fn_afterColData`
- args: `"업적년월="+sYYMM`
- outDatasets: ds_col=ds_output_col

## DTOs (Datasets)

### `ds_col` (14 cols)

| Column | Type | Size |
|---|---|---|
| 1 | STRING | 30 |
| 2 | STRING | 30 |
| 3 | STRING | 30 |
| 4 | STRING | 30 |
| 5 | STRING | 30 |
| 6 | STRING | 30 |
| 7 | STRING | 30 |
| 8 | STRING | 30 |
| 9 | STRING | 30 |
| 10 | STRING | 30 |
| 11 | STRING | 30 |
| 12 | STRING | 30 |
| 13 | STRING | 30 |
| 14 | STRING | 30 |

### `ds_list` (61 cols)

| Column | Type | Size |
|---|---|---|
| NM_REGION | STRING | 22 |
| NM_DIVISION | STRING | 50 |
| NM_BRANCH | STRING | 50 |
| NO_SORT | BIGDECIMAL | 20 |
| ROW_LEVEL | STRING | 1 |
| TOT_AVG03 | BIGDECIMAL | 40 |
| LIF_AVG03 | BIGDECIMAL | 40 |
| FIR_AVG03 | BIGDECIMAL | 40 |
| CAR_AVG03 | BIGDECIMAL | 40 |
| TOT_AVG12 | BIGDECIMAL | 40 |
| LIF_AVG12 | BIGDECIMAL | 40 |
| FIR_AVG12 | BIGDECIMAL | 40 |
| CAR_AVG12 | BIGDECIMAL | 40 |
| TOT_12 | BIGDECIMAL | 40 |
| LIF_12 | BIGDECIMAL | 40 |
| FIR_12 | BIGDECIMAL | 40 |
| CAR_12 | BIGDECIMAL | 40 |
| TOT_11 | BIGDECIMAL | 40 |
| LIF_11 | BIGDECIMAL | 40 |
| FIR_11 | BIGDECIMAL | 40 |
| CAR_11 | BIGDECIMAL | 40 |
| TOT_10 | BIGDECIMAL | 40 |
| LIF_10 | BIGDECIMAL | 40 |
| FIR_10 | BIGDECIMAL | 40 |
| CAR_10 | BIGDECIMAL | 40 |
| TOT_09 | BIGDECIMAL | 40 |
| LIF_09 | BIGDECIMAL | 40 |
| FIR_09 | BIGDECIMAL | 40 |
| CAR_09 | BIGDECIMAL | 40 |
| TOT_08 | BIGDECIMAL | 40 |
| LIF_08 | BIGDECIMAL | 40 |
| FIR_08 | BIGDECIMAL | 40 |
| CAR_08 | BIGDECIMAL | 40 |
| TOT_07 | BIGDECIMAL | 40 |
| LIF_07 | BIGDECIMAL | 40 |
| FIR_07 | BIGDECIMAL | 40 |
| CAR_07 | BIGDECIMAL | 40 |
| TOT_06 | BIGDECIMAL | 40 |
| LIF_06 | BIGDECIMAL | 40 |
| FIR_06 | BIGDECIMAL | 40 |
| CAR_06 | BIGDECIMAL | 40 |
| TOT_05 | BIGDECIMAL | 40 |
| LIF_05 | BIGDECIMAL | 40 |
| FIR_05 | BIGDECIMAL | 40 |
| CAR_05 | BIGDECIMAL | 40 |
| TOT_04 | BIGDECIMAL | 40 |
| LIF_04 | BIGDECIMAL | 40 |
| FIR_04 | BIGDECIMAL | 40 |
| CAR_04 | BIGDECIMAL | 40 |
| TOT_03 | BIGDECIMAL | 40 |
| LIF_03 | BIGDECIMAL | 40 |
| FIR_03 | BIGDECIMAL | 40 |
| CAR_03 | BIGDECIMAL | 40 |
| TOT_02 | BIGDECIMAL | 40 |
| LIF_02 | BIGDECIMAL | 40 |
| FIR_02 | BIGDECIMAL | 40 |
| CAR_02 | BIGDECIMAL | 40 |
| TOT_01 | BIGDECIMAL | 40 |
| LIF_01 | BIGDECIMAL | 40 |
| FIR_01 | BIGDECIMAL | 40 |
| CAR_01 | BIGDECIMAL | 40 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (15)
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_YYMM`: 수령년월
- `stc_03`: 15
- `stc_01`: 20
- `stc_12`: 10
- `stc_10`: 15
- `sta_cdAuthority02`: 조회기준
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3
- `stc_04`: 15

### Input Controls (1)
- **Radio** (1): rdo_gbn

### Combo/Radio Options
- **rdo_gbn** (Radio): 1=본부별 | 2=지사별 | 3=지점별

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | NM_REGION |  |
| 1 | 본부 | NM_REGION |  |
| 2 | 지사 | NM_DIVISION |  |
| 3 | 지점 | NM_BRANCH |  |
| 4 |  | TOT_AVG03 |  |
| 4 | 합계 | TOT_AVG03 |  |
| 5 | 생보 | LIF_AVG03 |  |
| 6 | 손보 | FIR_AVG03 |  |
| 7 | 자동차 | CAR_AVG03 |  |
| 8 |  | TOT_AVG12 |  |
| 8 | 합계 | TOT_AVG12 |  |
| 9 | 생보 | LIF_AVG12 |  |
| 10 | 손보 | FIR_AVG12 |  |
| 11 | 자동차 | CAR_AVG12 |  |
| 12 |  | TOT_01 |  |
| 12 | 합계 | TOT_01 |  |
| 13 | 생보 | LIF_01 |  |
| 14 | 손보 | FIR_01 |  |
| 15 | 자동차 | CAR_01 |  |
| 16 |  | TOT_02 |  |
| 16 | 합계 | TOT_02 |  |
| 17 | 생보 | LIF_02 |  |
| 18 | 손보 | FIR_02 |  |
| 19 | 자동차 | CAR_02 |  |
| 20 |  | TOT_03 |  |
| 20 | 합계 | TOT_03 |  |
| 21 | 생보 | LIF_03 |  |
| 22 | 손보 | FIR_03 |  |
| 23 | 자동차 | CAR_03 |  |
| 24 |  | TOT_04 |  |
| 24 | 합계 | TOT_04 |  |
| 25 | 생보 | LIF_04 |  |
| 26 | 손보 | FIR_04 |  |
| 27 | 자동차 | CAR_04 |  |
| 28 |  | TOT_05 |  |
| 28 | 합계 | TOT_05 |  |
| 29 | 생보 | LIF_05 |  |
| 30 | 손보 | FIR_05 |  |
| 31 | 자동차 | CAR_05 |  |
| 32 |  | TOT_06 |  |
| 32 | 합계 | TOT_06 |  |
| 33 | 생보 | LIF_06 |  |
| 34 | 손보 | FIR_06 |  |
| 35 | 자동차 | CAR_06 |  |
| 36 |  | TOT_07 |  |
| 36 | 합계 | TOT_07 |  |
| 37 | 생보 | LIF_07 |  |
| 38 | 손보 | FIR_07 |  |
| 39 | 자동차 | CAR_07 |  |
| 40 |  | TOT_08 |  |
| 40 | 합계 | TOT_08 |  |
| 41 | 생보 | LIF_08 |  |
| 42 | 손보 | FIR_08 |  |
| 43 | 자동차 | CAR_08 |  |
| 44 |  | TOT_09 |  |
| 44 | 합계 | TOT_09 |  |
| 45 | 생보 | LIF_09 |  |
| 46 | 손보 | FIR_09 |  |
| 47 | 자동차 | CAR_09 |  |
| 48 |  | TOT_10 |  |
| 48 | 합계 | TOT_10 |  |
| 49 | 생보 | LIF_10 |  |
| 50 | 손보 | FIR_10 |  |
| 51 | 자동차 | CAR_10 |  |
| 52 |  | TOT_11 |  |
| 52 | 합계 | TOT_11 |  |
| 53 | 생보 | LIF_11 |  |
| 54 | 손보 | FIR_11 |  |
| 55 | 자동차 | CAR_11 |  |
| 56 |  | TOT_12 |  |
| 56 | 합계 | TOT_12 |  |
| 57 | 생보 | LIF_12 |  |
| 58 | 손보 | FIR_12 |  |
| 59 | 자동차 | CAR_12 |  |
|  | No |  |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
