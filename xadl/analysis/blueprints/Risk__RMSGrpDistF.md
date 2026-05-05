# Risk\RMSGrpDistF.xfdl

## API Calls (1)

**1. line 49** — callback: `fn_afterSearch`
- args: `"적용년월=" + nData`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 256 |

### `ds_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 80 |
| 구성_정상 | BIGDECIMAL | 20 |
| 구성_관심 | BIGDECIMAL | 20 |
| 구성_요주의 | BIGDECIMAL | 20 |
| 구성_집중관리 | BIGDECIMAL | 20 |
| 구성_총합계 | BIGDECIMAL | 20 |
| 구성비_정상 | BIGDECIMAL | 20 |
| 구성비_관심 | BIGDECIMAL | 20 |
| 구성비_요주의 | BIGDECIMAL | 20 |
| 구성비_집중관리 | BIGDECIMAL | 20 |

## UI Components

### Labels (9)
- `stc_15`: 10
- `stc_35`: 10
- `stc_01`: 20
- `sta_dept`: 산출월
- `stc_03`: 15
- `stc_00`: 10
- `Static02`: RMS 본부별 분포 현황
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | FC 등급별 구성 | 구성_정상 |  |
| 1 | 정상 | 구성_정상 |  |
| 2 | 관심 | 구성_관심 |  |
| 3 | 요주의 | 구성_요주의 |  |
| 4 | 집중관리 | 구성_집중관리 |  |
| 5 | 총합계 | 구성_총합계 |  |
| 6 | FC 등급별 구성비 | 구성비_정상 |  |
| 6 | 정상 | 구성비_정상 |  |
| 7 | 관심 | 구성비_관심 |  |
| 8 | 요주의 | 구성비_요주의 |  |
| 9 | 집중관리 | 구성비_집중관리 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
