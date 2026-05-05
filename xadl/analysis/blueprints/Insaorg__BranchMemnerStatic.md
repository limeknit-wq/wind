# Insaorg\BranchMemnerStatic.xfdl

## API Calls (1)

**1. line 105** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_enrollstatus=ds_output

## DTOs (Datasets)

### `ds_enrollstatus` (14 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 당월 | STRING | 256 |
| 전월 | STRING | 256 |
| 전전월 | STRING | 256 |
| 사업단장 | STRING | 256 |
| 본부장 | STRING | 256 |
| 지점장 | STRING | 256 |
| FC | STRING | 256 |
| 내근 | STRING | 256 |
| ROW_LEVEL | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 기준년월 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (16)
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_03`: 15
- `stc_08`: 15
- `sta_FP`: 기준년월
- `stc_11`: 20
- `stc_02`: 15
- `sta_ynRetire04`: 조회기준
- `st_STitle`: 점포별 재적현황 리스트

### Input Controls (1)
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): A=사업단 | C=본부 | D=지점

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 재적인원 | 당월 |  |
| 3 | 당월 | 당월 |  |
| 4 | 전월 | 전월 |  |
| 5 | 전전월 | 전전월 |  |
| 6 | 재적대상(직책별) | 사업단장 |  |
| 6 | 사업단장 | 사업단장 |  |
| 7 | 본부장 | 본부장 |  |
| 8 | 지점장 | 지점장 |  |
| 9 | FC | FC |  |
| 10 | 내근 | 내근 |  |
|  | 소속 | 사업단명 |  |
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

## Validations (2)

- **[business]** `obj.index == 0` → 권한이 맞지 않습니다 !
- **[business]** `obj.index == 0 \|\| obj.index == 1` → 권한이 맞지 않습니다 !
