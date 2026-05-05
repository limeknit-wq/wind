# Pay\PayStandardSetPgm_F_2.xfdl

## API Calls (2)

**1. line 98** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 156** — callback: `fn_afterSave`
- args: `gbn=F2`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_Seed` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 50 |

### `ds_code` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 50 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| gbn | STRING | 10 |
| CD_DEPT | STRING | 10 |
| 수수료코드 | STRING | 10 |
| YYMM | STRING | 10 |
| 지급구분 | STRING | 10 |

### `ds_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 점포코드 | STRING | 10 |
| 적용년월시작 | STRING | 6 |
| 적용년월종료 | STRING | 6 |
| 수수료코드 | STRING | 10 |
| 수수료명 | STRING | 50 |
| seed구분 | STRING | 10 |
| 업적구간시작 | BIGDECIMAL | 20 |
| 업적구간종료 | BIGDECIMAL | 20 |
| 지급율 | BIGDECIMAL | 20 |
| 변경여부 | STRING | 10 |
| 본부명 | STRING | 50 |

## UI Components

### Labels (17)
- `st_STitle`: 수수료별 기준유지율
- `stc_35`: 10
- `sta_cdAuthority00`: 적용년월
- `stc_02`: 15
- `sta_cdAuthority01`: 수수료종류
- `stc_04`: 15
- `stc_05`: 15
- `stc_06`: 15
- `sta_cdAuthority02`: Seed구분
- `stc_00`: 15
- `stc_01`: 15
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_23`: 10
- `stc_01`: 15
- `sta_dept`: 조직

### Input Controls (2)
- **Combo** (2): cbo_CommissionGbn, cbo_SeedGbn

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 종료년월 | 적용년월종료 | @@@@-@@ |
| 2 | 수수료종류 | 수수료명 |  |
| 3 | Seed
 구분 | seed구분 |  |
| 4 | 업적차월구간 | 업적구간시작 |  |
| 4 | 시작차월 | 업적구간시작 |  |
| 5 | 종료차월 | 업적구간종료 |  |
| 6 | 지급율
 (%) | 지급율 | 0.00 |
|  | 적용년월 | 적용년월시작 | @@@@-@@ |
|  | 시작년월 | 적용년월시작 | @@@@-@@ |

### Buttons (12)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_del`: **행삭제** → `btn_02_onclick`
- `btn_add`: **행추가** → `btn_01_onclick`
- `btn_copy`: **행복사** → `btn_03_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_search`: **조회** → `fn_search`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (4)

- **[required]** `Base.isEmpty(aData[1].code)` → 등록할 지점을 선택하세요
- **[business]** `sComCD == '' \|\| sComCD == 'A'` → 등록할 [수수료종류]를 선택하세요
- **[business]** `sSeedCD == '' \|\| sSeedCD == 'A'` → 등록할 [Seed구분]을 선택하세요
- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
