# Pay\PayPB2Give.xfdl

## API Calls (1)

**1. line 92** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 조회구분 | STRING | 50 |
| 점포코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 보험사코드 | STRING | 10 |
| 상이자료조회 | STRING | 1 |
| 작업자 | STRING | 10 |

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 직책코드 | STRING | 10 |
| 직책명 | STRING | 50 |
| 지급율 | FLOAT | 10 |
| 유지고13회 | BIGDECIMAL | 256 |
| 지급액 | BIGDECIMAL | 256 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 50 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 50 |

## UI Components

### Labels (15)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 지급년월
- `sta_sw`: 사원
- `stc_04`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_05`: 15

### Input Controls (3)
- **Edit** (2): edt_sw_cd, edt_sw_nm
- **CheckBox** (1): chk_jeGbn

### UI ↔ Dataset Bindings (3)
- `div_search.edt_sw_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sw_nm.value` ↔ `ds_input.사원명`
- `chk_jeGbn.value` ↔ `ds_input.재직여부`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지점명 | 지점명 |  |
| 3 | 팀명 | 팀명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 사원명 | 사원명 |  |
| 6 | 직책 | 직책명 |  |
| 7 | 지급율 | 지급율 |  |
| 8 | 13회유지고 | 유지고13회 |  |
| 9 | 지급액 | 지급액 |  |
|  | 지급년월 | 지급년월 |  |

### Buttons (7)
- `btn_initSw`: **..** → `div_search_btn_initSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
