# Pay\PayRedemptionF_Jisa.xfdl

## API Calls (1)

**1. line 66** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 업적년월 | STRING | 256 |

### `ds_list` (7 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 실지급액 | BIGDECIMAL | 256 |

## UI Components

### Labels (12)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_40`: 10
- `st_STitle`: 미환수 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지사명 | 지사명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 실지급액 | 실지급액 |  |
|  | 업적년월 | 업적년월 | yyyy-MM |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_all`: **전체** → `btn_all_onclick`
- `btn_lastMonth`: **전월** → `btn_lastMonth_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
