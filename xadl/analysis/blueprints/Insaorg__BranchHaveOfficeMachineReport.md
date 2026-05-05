# Insaorg\BranchHaveOfficeMachineReport.xfdl

## API Calls (2)

**1. line 104** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 159** — callback: `fn_afterSearchISR`
- outDatasets: ds_isr=ds_output

## DTOs (Datasets)

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 255 |
| 보험사코드 | STRING | 255 |

### `ds_isr` (3 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| NO_SORT | INT | 11 |

### `ds_list` (27 cols)

| Column | Type | Size |
|---|---|---|
| NM_REGION | STRING | 256 |
| NM_DIVISION | STRING | 256 |
| NM_BRANCH | STRING | 256 |
| NM_ISRCORP | STRING | 256 |
| REC_NUMBER | STRING | 256 |
| M01_MANAGE | STRING | 256 |
| M01_MEMO | STRING | 256 |
| M01_COUNT | STRING | 256 |
| M02_MANAGE | STRING | 256 |
| M02_MEMO | STRING | 256 |
| M02_COUNT | STRING | 256 |
| M03_MANAGE | STRING | 256 |
| M03_MEMO | STRING | 256 |
| M03_COUNT | STRING | 256 |
| M04_MANAGE | STRING | 256 |
| M04_MEMO | STRING | 256 |
| M04_COUNT | STRING | 256 |
| M05_MANAGE | STRING | 256 |
| M05_MEMO | STRING | 256 |
| M05_COUNT | STRING | 256 |
| M06_MANAGE | STRING | 256 |
| M06_MEMO | STRING | 256 |
| M06_COUNT | STRING | 256 |
| M07_MANAGE | STRING | 256 |
| M07_MEMO | STRING | 256 |
| M07_COUNT | STRING | 256 |
| NO_SORT | STRING | 256 |

## UI Components

### Labels (15)
- `stc_40`: 15
- `st_STitle`: 전산기기 보유 현황
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 5
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority00`: 보험사
- `stc_01`: 10
- `stc_06`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15

### Input Controls (1)
- **Combo** (1): cbo_cdType

### UI ↔ Dataset Bindings (1)
- `div_search.cbo_cdType.value` ↔ `ds_input.보험사코드`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사 | NM_DIVISION |  |
| 2 | 지점 | NM_BRANCH |  |
| 3 | 공급처 | NM_ISRCORP |  |
| 4 | 데스크탑 | M01_MANAGE |  |
| 4 | 본체 | M01_MANAGE |  |
| 5 | 비고 | M01_MEMO |  |
| 6 | 프린터 | M02_MANAGE |  |
| 7 | 비고 | M02_MEMO |  |
| 8 | 모니터 | M03_MANAGE |  |
| 9 | 비고 | M03_MEMO |  |
| 10 | 스캐너 | M04_MANAGE |  |
| 11 | 비고 | M04_MEMO |  |
| 12 | 노트북 | M05_MANAGE |  |
| 13 | 비고 | M05_MEMO |  |
| 14 | 복사기 | M06_MANAGE |  |
| 15 | 비고 | M06_MEMO |  |
| 16 | VPN | M07_MANAGE |  |
| 17 | 비고 | M07_MEMO |  |
|  | 소속 | NM_REGION |  |
|  | 본부 | NM_REGION |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
