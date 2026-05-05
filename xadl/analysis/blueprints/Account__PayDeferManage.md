# Account\PayDeferManage.xfdl

## API Calls (2)

**1. line 83** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 123** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보류구분 | STRING | 256 |
| 기준년월 | STRING | 256 |
| 점포코드 | STRING | 256 |

### `ds_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보류구분 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 보류시작일 | STRING | 256 |
| 보류종료일 | STRING | 256 |
| 보류여부 | STRING | 256 |
| 보류사유 | STRING | 256 |

### `ds_yn` (2 cols)

| Column | Type | Size |
|---|---|---|
| gbn_code | STRING | 256 |
| gbn_name | STRING | 256 |

## UI Components

### Labels (19)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_sw`: 사원
- `stc_04`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_02`: 20
- `sta_sw00`: 보류구분
- `stc_03`: 15
- `stc_40`: 10
- `st_STitle`: 보류자 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `sta_riceiveDT`: 기준년월
- `stc_01`: 15

### Input Controls (3)
- **Edit** (2): edt_SawonCd, edt_SawonNm
- **Combo** (1): cbo_deferGbn

### UI ↔ Dataset Bindings (3)
- `div_search.cbo_deferGbn.value` ↔ `ds_input.보류구분`
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 4 | 사업단 | 사업단명 |  |
| 5 | 본부 | 본부명 |  |
| 6 | 지점 | 지점명 |  |
| 7 | 보류구분 | 보류구분 |  |
| 8 | 보류시작일 | 보류시작일 |  |
| 9 | 보류종료일 | 보류종료일 |  |
| 10 | 보류여부 | 보류여부 |  |
| 11 | 보류사유 | 보류사유 |  |
|  | 보류번호 | 일련번호 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 사업단 | 사업단명 |  |
| 4 | 본부 | 본부명 |  |
| 5 | 지점 | 지점명 |  |
| 6 | 보류구분 | 보류구분 |  |
| 7 | 보류시작일 | 보류시작일 |  |
| 8 | 보류종료일 | 보류종료일 |  |
| 9 | 보류여부 | 보류여부 |  |
| 10 | 보류사유 | 보류사유 |  |
|  | 보류번호 | 일련번호 |  |

### Buttons (9)
- `btn_reset00`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
