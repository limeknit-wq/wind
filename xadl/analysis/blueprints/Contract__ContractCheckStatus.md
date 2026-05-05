# Contract\ContractCheckStatus.xfdl

## API Calls (1)

**1. line 103** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| SHOP_CD | STRING | 256 |
| CON_SDATE | STRING | 256 |
| CON_EDATE | STRING | 256 |

### `ds_list` (20 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 합계건 | STRING | 256 |
| 합계등록 | STRING | 256 |
| 합계율 | STRING | 256 |
| 장기건 | STRING | 256 |
| 장기등록 | STRING | 256 |
| 장기율 | STRING | 256 |
| 자동차건 | STRING | 256 |
| 자동차등록 | STRING | 256 |
| 자동차율 | STRING | 256 |
| 일반건 | STRING | 256 |
| 일반등록 | STRING | 256 |
| 일반율 | STRING | 256 |
| 순서3 | STRING | 256 |
| 순서4 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (14)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_17`: 15
- `sta_conDate`: 계약일자
- `stc_16`: 15
- `sta_monthCal02`: 조회기준
- `stc_06`: 15
- `stc_01`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15

### Input Controls (1)
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): A=본부별 | B=지사별 | C=지점별

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 합계 | 합계건 |  |
| 4 | 계약건 | 합계건 |  |
| 5 | 접수건 | 합계등록 |  |
| 6 | 접수율 | 합계율 |  |
| 7 | 장기보험 | 장기건 |  |
| 7 | 계약건 | 장기건 |  |
| 8 | 접수건 | 장기등록 |  |
| 9 | 접수율 | 장기율 |  |
| 10 | 자동차보험 | 자동차건 |  |
| 10 | 계약건 | 자동차건 |  |
| 11 | 접수건 | 자동차등록 |  |
| 12 | 접수율 | 자동차율 |  |
| 13 | 일반보험 | 일반건 |  |
| 13 | 계약건 | 일반건 |  |
| 14 | 접수건 | 일반등록 |  |
| 15 | 접수율 | 일반율 |  |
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
