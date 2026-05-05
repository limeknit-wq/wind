# Risk\RMSExtantRiskF.xfdl

## API Calls (2)

**1. line 52** — callback: `fn_afterSearch`
- args: `"적용년월="	+ nData
		  + " 조회사원="	+ gv_userId`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 105** — callback: `fn_afterSearchCode`
- inDatasets: ds_input=
- outDatasets: ds_gubun=ds_output

## DTOs (Datasets)

### `ds_gubun` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 평가등급 | STRING | 256 |

### `ds_list` (21 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 사업단 | STRING | 10 |
| 본부 | STRING | 10 |
| 지점 | STRING | 10 |
| 센터 | STRING | 10 |
| 팀 | STRING | 10 |
| 직상점포코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 잔존리스크 | BIGDECIMAL | 20 |
| 순서3 | BIGDECIMAL | 20 |
| 순서4 | INT | 11 |
| sup_사업단 | STRING | 1 |
| sup_본부 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_센터 | STRING | 1 |
| sup_팀 | STRING | 1 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (16)
- `stc_15`: 10
- `stc_35`: 10
- `stc_01`: 20
- `sta_dept`: 산출월
- `stc_03`: 15
- `stc_05`: 15
- `stc_04`: 15
- `stc_00`: 15
- `sta_dept01`: 평가등급
- `sta_dept00`: 조회기준
- `stc_02`: 15
- `stc_17`: 15
- `stc_00`: 10
- `Static02`: 조직별 잔존 리스크 현황
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (3)
- **Combo** (1): cbo_gubun
- **Radio** (1): Radio00
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **Radio00** (Radio): A=사업단 | B=본부 | C=지점 | D=센터(팀) | E=팀 | F=FC

### UI ↔ Dataset Bindings (1)
- `div_search.cbo_gubun.value` ↔ `ds_input.평가등급`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 조직구분 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 센터 | 센터명 |  |
| 5 | 조직구분 | 팀명 |  |
| 5 | 팀 | 팀명 |  |
| 6 | 사원 | 사원코드 |  |
| 6 | 사번 | 사원코드 |  |
| 7 | 성명 | 사원명 |  |
| 8 | 잔존리스크 | 잔존리스크 |  |
|  | No |  |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
