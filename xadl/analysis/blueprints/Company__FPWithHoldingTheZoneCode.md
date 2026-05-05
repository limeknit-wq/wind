# Company\FPWithHoldingTheZoneCode.xfdl

## API Calls (2)

**1. line 56** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 102** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 주민번호 | STRING | 20 |
| 더존코드 | STRING | 10 |
| 이름 | STRING | 50 |

### `ds_list` (4 cols)

| Column | Type | Size |
|---|---|---|
| NO_RES | STRING | 20 |
| DZ_CODE | STRING | 10 |
| NM_EMP | STRING | 50 |
| 엑셀 | STRING | 1 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (15)
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `stc_00`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 10
- `sta_pNM`: 이름
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `stc_23`: 5
- `sta_wonsusa`: 주민번호
- `sta_bohum`: 더존코드

### Input Controls (4)
- **Edit** (2): edt_nm, edt_code
- **Radio** (1): Radio00
- **MaskEdit** (1): mdt_jumin

### Combo/Radio Options
- **Radio00** (Radio): A=보기 | B=닫기

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 더존코드 |  |  |
| 2 | 이름 |  |  |
|  | 주민번호 |  |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 더존코드 | DZ_CODE |  |
| 2 | 이름 | NM_EMP |  |
|  | 주민번호 | NO_RES | expr:NO_RES == '' ? '' : '######-{#######}' |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_03`: **더존코드 엑셀자료 업로드** → `btn_ExcelUP_onclick`
- `btn04`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
