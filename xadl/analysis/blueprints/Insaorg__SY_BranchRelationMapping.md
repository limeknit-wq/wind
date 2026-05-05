# Insaorg\SY_BranchRelationMapping.xfdl

## API Calls (3)

**1. line 89** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 102** — callback: `fn_afterSearch1`
- args: `빈값=Y 점포레벨=5`
- outDatasets: ds_dept=ds_output1

**3. line 162** — callback: `fn_afterSave`
- args: `"등록자사원코드="+fv_NO_EMP`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_OutList` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 80 |

### `ds_close` (2 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 256 |
| YN_CLOSE | STRING | 256 |

### `ds_dept` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 수수료대상유무 | STRING | 256 |

### `ds_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 지역 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 이전점포코드 | STRING | 256 |
| 이전점포명 | STRING | 256 |
| 이전도입점포코드 | STRING | 256 |
| 본점코드 | STRING | 256 |
| 본점 | STRING | 256 |
| 도입점포코드 | STRING | 256 |
| 도입점포명 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (11)
- `stc_40`: 15
- `st_STitle`: 점포리스트
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_11`: 15
- `sta_cdAuthority04`: 정산대상

### Input Controls (1)
- **Combo** (1): Combo00

### Combo/Radio Options
- **Combo00** (Combo): A=--전체-- | T=예 | F=아니오

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 점포코드 | 점포코드 |  |
| 2 | 점포명 | 점포명 |  |
| 3 |  본점 | 본점코드 |  |
| 4 | 도입지사 | 도입점포코드 |  |
|  | 본부 | 지역 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
