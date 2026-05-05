# Pay\PayPaymentFeeAll.xfdl

## API Calls (2)

**1. line 73** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 102** — callback: `fn_afterCalc`
- inDatasets: ds_input=ds_input

## DTOs (Datasets)

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 256 |
| 수수료집계구분 | STRING | 256 |
| 수수료코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `ds_list` (17 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 지급년월 | STRING | 6 |
| 수수료코드 | STRING | 10 |
| 하위수수료코드 | STRING | 10 |
| 마감구분 | STRING | 10 |
| 수수료분류 | STRING | 50 |
| 수수료명 | STRING | 50 |
| 하위수수료명 | STRING | 50 |
| 건별마감 | STRING | 1 |
| 건별마감_비고 | STRING | 200 |
| 수수료정산 | STRING | 1 |
| 정렬순서 | INT | 11 |
| 정렬순서2 | INT | 11 |
| 건수 | BIGDECIMAL | 12 |
| 지급액 | BIGDECIMAL | 20 |
| 수수료정산기준 | STRING | 1 |
| 개별집계 | STRING | 256 |

## UI Components

### Labels (12)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `sta_cdAuthority`: 지급년월
- `stc_01`: 15
- `Static00`: 전체집계시에만  사용가능.
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_05`: 15
- `sta_dept`: 조직

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 마감구분 | 마감구분 |  |
| 2 | 수수료분류 | 수수료분류 |  |
| 3 | 수수료명 | 수수료명 |  |
| 4 | 하위수수료명 | 하위수수료명 |  |
| 5 | 건수 | 건수 |  |
| 6 | 지급액 | 지급액 |  |
| 7 | 개별집계 | 개별집계 |  |
|  | 지급년월 | 지급년월 | yyyy-MM |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
