# Risk\Report_10.xfdl

## API Calls (3)

**1. line 56** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 111** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_genDate=ds_output

**3. line 143** — callback: `fn_afterSearch2`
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

### `ds_list` (8 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 구분 | STRING | 256 |
| 일시 | STRING | 256 |
| 장소 | STRING | 256 |
| 참여인원 | STRING | 256 |
| 교육내용 | STRING | 256 |
| 교육시간 | STRING | 256 |
| 비고 | STRING | 256 |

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
- `st_STitle`: 설계사 대상 의무/추가 교육

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 구분 | 구분 |  |
| 2 | 일시 | 일시 |  |
| 3 | 장소 | 장소 |  |
| 4 | 참여인원 | 참여인원 |  |
| 5 | 교육내용 | 교육내용 |  |
| 6 | 교육시간 | 교육시간 |  |
| 7 | 비고 | 비고 |  |
|  | 일련번호 | 일련번호 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **의무/추가 교육 추출** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
