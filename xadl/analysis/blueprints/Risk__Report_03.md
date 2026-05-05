# Risk\Report_03.xfdl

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

### `ds_list` (5 cols)

| Column | Type | Size |
|---|---|---|
| 번호 | STRING | 256 |
| 구분 | STRING | 256 |
| 보험사 | STRING | 256 |
| 신계약건수 | STRING | 256 |
| 신계약금액 | STRING | 256 |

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
- `st_STitle`: 신계약현황(생보)

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 구분 | 구분 |  |
| 2 | 보험회사 | 보험사 |  |
| 3 | 당분기 (누계) | 신계약건수 |  |
| 3 | 생명보험 | 신계약건수 |  |
| 3 | 신계약건수 | 신계약건수 |  |
| 4 | 신계약금액 | 신계약금액 |  |
|  | 번호 | (expr) |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **생보 신계약 추출** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
