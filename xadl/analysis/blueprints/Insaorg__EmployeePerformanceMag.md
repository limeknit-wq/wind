# Insaorg\EmployeePerformanceMag.xfdl

## API Calls (1)

**1. line 113** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 성과구간제외 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 구간시작년도 | STRING | 256 |
| 구간종료년도 | STRING | 256 |
| 직군 | STRING | 256 |
| 재직상태 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 형태 | STRING | 256 |

### `ds_list` (22 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 연차 | INT | 11 |
| 입사일자 | STRING | 8 |
| 재직구분명 | STRING | 100 |
| 내근재직상태 | STRING | 2 |
| 직군코드 | STRING | 2 |
| 직책코드 | STRING | 10 |
| 승진예정일 | STRING | 6 |
| 상2016 | STRING | 10 |
| 하2016 | STRING | 10 |
| 상2017 | STRING | 10 |
| 하2017 | STRING | 10 |
| 작년상 | STRING | 10 |
| 작년하 | STRING | 10 |
| 올해상 | STRING | 10 |
| 올해하 | STRING | 10 |
| 후년상 | STRING | 10 |
| 후년하 | STRING | 10 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (31)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 20
- `sta_dept01`: 직군
- `stc_02`: 15
- `stc_06`: 15
- `sta_dept02`: 재직상태
- `stc_10`: 15
- `stc_00`: 15
- `stc_08`: 15
- `sta_recruitFP`: 사원
- `stc_03`: 15
- `stc_07`: 15
- `sta_dept00`: 입사기간
- `Static00`: ~
- `stc_04`: 15
- `stc_05`: 15
- `stc_04`: 15
- `sta_dept03`: 성과구간
- `stc_05`: 15
- `stc_11`: 15
- `stc_19`: 15
- `sta_cdAuthority03`: 형태
- `stc_20`: 15
- `stc_12`: 20
- `stc_13`: 5
- `stc_40`: 15
- `stc_15`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (6)
- **Edit** (2): edt_FPcd, edt_FPnm
- **Combo** (3): Combo00, Combo01, Combo04
- **CheckBox** (1): CheckBox00

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd.value` ↔ `ds_input.사원코드`
- `div_search.edt_FPnm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 직군 | 직군코드 |  |
| 3 | 본부명 | 본부명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 직급 | 직책코드 |  |
| 6 | 연차 | 연차 |  |
| 7 | 입사일자 | 입사일자 |  |
| 8 | 내근
 재직상태 | 내근재직상태 |  |
| 9 | 승진예정일 | 승진예정일 | yyyy-MM |
| 10 | 상2016 | 상2016 |  |
| 11 | 하2016 | 하2016 |  |
| 12 | 상2017 | 상2017 |  |
| 13 | 하2017 | 하2017 |  |
| 14 | 작년상 | 작년상 |  |
| 15 | 작년하 | 작년하 |  |
| 16 | 올해상 | 올해상 |  |
| 17 | 올해하 | 올해하 |  |
| 18 | 후년상 | 후년상 |  |
| 19 | 후년하 | 후년하 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (7)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
