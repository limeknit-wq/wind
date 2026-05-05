# Risk\RMSRisk_SetWeightF.xfdl

## API Calls (3)

**1. line 52** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 90** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_list:U

**3. line 151** — callback: `fn_afterSearchCode`
- inDatasets: ds_input=ds_input
- outDatasets: ds_gubun=ds_output

## DTOs (Datasets)

### `ds_gubun` (3 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |
| STR_RELATION1 | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 256 |
| GBN | STRING | 256 |

### `ds_list` (5 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 256 |
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |
| STR_RELATION1 | STRING | 256 |
| subject | STRING | 256 |

## UI Components

### Labels (9)
- `sta_dept`: 구분
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_00`: 10
- `Static02`: RMS 가중치 현황
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (1)
- **Combo** (1): cbo_gubun

### UI ↔ Dataset Bindings (1)
- `div_search.cbo_gubun.value` ↔ `ds_input.CL_CODE`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 코드 | CD_CODE |  |
| 2 | 상세명칭 | NM_CODE |  |
| 3 | 가중치 | STR_RELATION1 |  |
|  | 구분 | subject |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
