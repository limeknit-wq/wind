# Risk\Report_06.xfdl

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

### `ds_list` (5 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 전년동월설계사 | STRING | 256 |
| 등록중인설계사 | STRING | 256 |
| 정착등록설계사 | STRING | 256 |
| 13월차정착율 | STRING | 256 |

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
- `st_STitle`: 13차월 설계사 정착율

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 전년 동월
 신규등록
  설계사 (A) | 전년동월설계사 |  |
| 2 | (A) 중 13월차
 등록중인
 설계사 (B) | 등록중인설계사 |  |
| 3 | 정착 등록
 설계사 (C) | 정착등록설계사 |  |
| 4 | 13월차
 정착률
 (D=C/A*100) | 정착률 |  |
|  | 구분 | 기준월도 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **13차월 설계사 정착율 추출** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
