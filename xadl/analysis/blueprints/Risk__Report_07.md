# Risk\Report_07.xfdl

## API Calls (3)

**1. line 83** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 138** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**3. line 170** — callback: `fn_afterSearch2`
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

### `ds_list` (7 cols)

| Column | Type | Size |
|---|---|---|
| 기준월도 | STRING | 256 |
| 월말등록설계사 | STRING | 256 |
| 신규등록설계사 | STRING | 256 |
| 기준설계사 | STRING | 256 |
| 비가동설계사 | STRING | 256 |
| 가동전환설계사 | STRING | 256 |
| 설계사가동율 | STRING | 256 |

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
- `st_STitle`: 설계사 가동율

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 월말등록설계사
 (A) | 월말등록설계사 |  |
| 2 | 신규등록설계사
 (B) | 신규등록설계사 |  |
| 3 | 기준설계사
 (C=A-B) | 기준설계사 |  |
| 4 | 비가동설계사
 (D) | 비가동설계사 |  |
| 5 | 가동전환설계사 | 가동전환설계사 |  |
| 6 | 설계사가동률
 (E=((C-D)/C)*100) | 설계사가동률 |  |
|  | 해당월 | 기준월도 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **설계사 가동율 추출** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
