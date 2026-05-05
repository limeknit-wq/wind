# Risk\Report_05.xfdl

## API Calls (3)

**1. line 81** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 136** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**3. line 168** — callback: `fn_afterSearch2`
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

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| 번호 | STRING | 256 |
| Column0 | STRING | 256 |
| 지점명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 생보건수 | STRING | 256 |
| 일반건수 | STRING | 256 |
| 장기건수 | STRING | 256 |
| 자차건수 | STRING | 256 |
| 손보건수 | STRING | 256 |
| 소계_건수 | STRING | 256 |
| 생보금액 | STRING | 256 |
| 일반금액 | STRING | 256 |
| 장기금액 | STRING | 256 |
| 자차금액 | STRING | 256 |
| 손보금액 | STRING | 256 |
| 소계_금액 | STRING | 256 |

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
- `st_STitle`: (협회등록)지점별 실적

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단명 | 사업단명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 지점코드 | 지점코드 |  |
| 4 | 신계약 건수 | 생보건수 |  |
| 4 | 생명보험 | 생보건수 |  |
| 5 | ①일반 | 일반건수 |  |
| 6 | ②장기 | 장기건수 |  |
| 7 | ③자동차 | 자차건수 |  |
| 8 | 손해보험
 (①+②+③) | 손보건수 |  |
| 9 | 소계 | 소계_건수 |  |
| 10 | 신계약 금액 | 생보금액 |  |
| 10 | 생명보험 | 생보금액 |  |
| 11 | ①일반 | 일반금액 |  |
| 12 | ②장기 | 장기금액 |  |
| 13 | ③자동차 | 자차금액 |  |
| 14 | 손해보험
 (①+②+③) | 손보금액 |  |
| 15 | 소계 | 소계_금액 |  |
|  | 번호 | (expr) |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **지점별 실적 추출** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
