# Company\ItemCodePgm.xfdl

## API Calls (2)

**1. line 79** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 131** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_bojongD` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 10 |
| NO_SORT | INT | 11 |

### `ds_excel` (5 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 255 |
| 보험상품코드 | STRING | 255 |
| 보험상품명 | STRING | 255 |
| 보종코드 | STRING | 255 |
| 보종상세코드 | STRING | 255 |

### `ds_excel2` (3 cols)

| Column | Type | Size |
|---|---|---|
| 원수사명 | STRING | 255 |
| 보종명 | STRING | 255 |
| 보종상세 | STRING | 255 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 20 |
| 보험상품코드 | STRING | 20 |
| 보험상품명 | STRING | 200 |
| 보종코드 | STRING | 20 |

### `ds_insure` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 10 |
| NO_SORT | INT | 11 |

### `ds_list` (7 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 10 |
| 보험상품코드 | STRING | 10 |
| 보험상품명 | STRING | 200 |
| 보종코드 | STRING | 10 |
| 보종상세코드 | STRING | 10 |
| 상품군코드 | STRING | 10 |
| 사용유무 | STRING | 1 |

## UI Components

### Labels (20)
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `sta_wonsusa`: 원수사
- `stc_00`: 15
- `stc_02`: 15
- `sta_pNM`: 상품명
- `stc_03`: 15
- `sta_bohum`: 보험종목
- `stc_04`: 15
- `stc_05`: 10
- `stc_23`: 5
- `stc_06`: 20
- `sta_wonsusa00`: 상품코드
- `stc_07`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `stc_23`: 5
- `st_STitle`: 상품코드관리

### Input Controls (4)
- **Edit** (2): edt_pNM, edt_pCD
- **Combo** (2): cbo_WSS, cbo_bojong

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 상품코드 | 보험상품코드 |  |
| 2 | 상품명 | 보험상품명 |  |
| 3 | 보종명 | 보종코드 |  |
| 4 | 보종상세코드 | 보종상세코드 |  |
|  | 원수사 | 보험사코드 |  |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 원수사명 | 원수사명 |  |
| 2 |  |  |  |
| 3 | 보종명 | 보종명 |  |
| 4 |  |  |  |
| 5 | 보종상세 | 보종상세 |  |
|  |  |  |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 상품코드 | 보험상품코드 |  |
| 2 | 상품명 | 보험상품명 |  |
| 3 | 보종코드 | 보종코드 |  |
| 4 | 보종상세코드 | 보종상세코드 |  |
|  | 원수사 | 보험사코드 |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_03`: **상품코드 엑셀자료 업로드** → `btn_ExcelUP_onclick`
- `btn_04`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
