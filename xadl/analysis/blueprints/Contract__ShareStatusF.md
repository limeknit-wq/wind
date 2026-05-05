# Contract\ShareStatusF.xfdl

## API Calls (1)

**1. line 85** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_Bonbu` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |

### `ds_insu` (3 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |
| 보험사구분 | STRING | 256 |

### `ds_list` (14 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 공유구분 | STRING | 256 |
| 공유율 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록자 | STRING | 256 |
| 시스템일자 | STRING | 256 |
| 수정자 | STRING | 256 |
| 수정일자 | STRING | 256 |

## UI Components

### Labels (9)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_01`: 10
- `stc_15`: 10
- `st_STitle`: 쉐어(공유)현황
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_dept`: 조직

### Grid Columns

**`ex_Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 증권번호 | 증권번호 |  |
| 3 | 공유사원코드 | 사원코드 |  |
| 4 | 공유사원명 | 사원명 |  |
| 5 | 공유구분 | 공유구분 |  |
| 6 | 공유율 | 공유율 |  |
| 7 | 비고 | 비고 |  |
|  | 사업단명 | 사업단명 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
