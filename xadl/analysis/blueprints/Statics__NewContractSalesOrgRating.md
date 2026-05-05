# Statics\NewContractSalesOrgRating.xfdl

## API Calls (1)

**1. line 87** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 순위조건 | STRING | 10 |
| 생손보 | STRING | 10 |
| 점포코드 | STRING | 10 |
| 조직단위 | STRING | 10 |

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 지점코드 | STRING | 10 |
| 팀명 | STRING | 50 |
| 팀코드 | STRING | 10 |
| 직상점포 | STRING | 10 |
| 소속장 | STRING | 50 |
| 건수 | BIGDECIMAL | 256 |
| MC | BIGDECIMAL | 256 |
| 전월MC | BIGDECIMAL | 256 |
| 월납 | BIGDECIMAL | 256 |
| 비월납 | BIGDECIMAL | 256 |
| 일시납 | BIGDECIMAL | 256 |
| 전월대비 | BIGDECIMAL | 256 |
| 메트MC | BIGDECIMAL | 256 |
| 신인C | BIGDECIMAL | 256 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (24)
- `stc_40`: 15
- `sta_unitGbn`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_10`: 15
- `stc_18`: 20
- `stc_02`: 10
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 15
- `sta_rankGbn`: 조회년월
- `stc_06`: 15
- `stc_07`: 15
- `stc_08`: 15
- `sta_unitGbn00`: 순위조건
- `sta_unitGbn01`: 보험사
- `stc_01`: 15
- `sta_unitGbn02`: 조직단위
- `st_STitle`: 마감순위(조직별)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `st_STitle00`: 손보기준 : 장기만 포함(일반,자동차제외)

### Input Controls (3)
- **Combo** (1): cbo_rank
- **Radio** (2): Radio00, Radio01

### Combo/Radio Options
- **Radio00** (Radio): 전체 | L=생보 | N=손보
- **Radio01** (Radio): 지점=지점 | 팀=팀

### UI ↔ Dataset Bindings (3)
- `div_search.Radio00.value` ↔ `ds_input.생손보`
- `div_search.cbo_rank.value` ↔ `ds_input.순위조건`
- `div_search.Radio01.value` ↔ `ds_input.조직단위`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 지점장 | 소속장 |  |
| 4 | 팀명 | 팀명 |  |
| 5 | 팀장 | 소속장 |  |
| 6 | 건수 | 건수 |  |
| 7 | MC | 메트MC |  |
| 8 | 신인C | 신인C |  |
| 9 | MC
 +신인C | MC |  |
| 10 | 전월비
 (MC+신인C) | 전월MC |  |
| 11 | 월납 | 월납 |  |
| 12 | 비월납 | 비월납 |  |
| 13 | 일시납 | 일시납 |  |
|  | 순위 | (expr) |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
