# Risk\Report_04.xfdl

## API Calls (3)

**1. line 80** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 135** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**3. line 167** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_genDate` (2 cols)

| Column | Type | Size |
|---|---|---|
| 최종년도 | STRING | 256 |
| 최종분기 | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 기준년도 | STRING | 256 |
| 기준분기 | STRING | 256 |

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| 번호 | STRING | 256 |
| 구분 | STRING | 256 |
| 보험사 | STRING | 256 |
| 일반건수 | STRING | 256 |
| 일반금액 | STRING | 256 |
| 장기건수 | STRING | 256 |
| 장기금액 | STRING | 256 |
| 자차건수 | STRING | 256 |
| 자차금액 | STRING | 256 |
| 합계건수 | STRING | 256 |
| 합계금액 | STRING | 256 |

## UI Components

### Labels (11)
- `stc_40`: 15
- `stc_09`: 20
- `stc_35`: 10
- `stc_27`: 10
- `sta_FP03`: 최종추출년월 : 
- `sta_riceiveDT00`: 기준분기
- `stc_00`: 15
- `stc_01`: 15
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `st_STitle`: 신계약현황(손보)

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 구분 | 구분 |  |
| 2 | 보험회사 | 보험사 |  |
| 3 | 당분기 (누계) | 일반건수 |  |
| 3 | 손해보험(①일반) | 일반건수 |  |
| 3 | 일반건수 | 일반건수 |  |
| 4 | 일반금액 | 일반금액 |  |
| 5 | 손해보험(②장기) | 장기건수 |  |
| 5 | 장기건수 | 장기건수 |  |
| 6 | 장기금액 | 장기금액 |  |
| 7 | 손해보험(③자동차) | 자차건수 |  |
| 7 | 자동차건수 | 자차건수 |  |
| 8 | 자동차금액 | 자차금액 |  |
| 9 | 손해보험(소계=①+②+③) | 합계건수 |  |
| 9 | 소계건수 | 합계건수 |  |
| 10 | 소계금액 | 합계금액 |  |
|  | 번호 | (expr) |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **손보 신계약 추출** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
