# Company\IAAGoodLogPgm.xfdl

## API Calls (1)

**1. line 214** — callback: `callbackName`
- args: `args`

## DTOs (Datasets)

### `ds_dti` (9 cols)

| Column | Type | Size |
|---|---|---|
| 상세일련번호 | STRING | 256 |
| 신청년월 | STRING | 256 |
| 신청년월일련번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 보험상품 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (12)
- `sta_collectFP00`: 영업조직
- `stc_35`: 10
- `stc_00`: 10
- `sta_collectFP01`: 신청기간
- `stc_01`: 10
- `stc_02`: 25
- `stc_09`: 10
- `stc_10`: 10
- `sta_collectFP03`: 통계분류
- `stc_04`: 10
- `stc_12`: 10
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): 10=지사별 | 20=보험사별 | 30=상품별 | 40=일자별 | 50=년월별

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사명 | 지사명 |  |
| 2 | 건수 | 건수 |  |
|  | 본부명 | 본부명 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
