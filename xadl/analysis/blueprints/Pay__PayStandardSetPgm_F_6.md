# Pay\PayStandardSetPgm_F_6.xfdl

## API Calls (2)

**1. line 95** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 151** — callback: `fn_afterSave`
- args: `gbn=F6`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_code` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 50 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| gbn | STRING | 10 |
| CD_DEPT | STRING | 256 |
| 수수료코드 | STRING | 10 |
| YYMM | STRING | 10 |

### `ds_list` (13 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 점포코드 | STRING | 10 |
| 적용년월시작 | STRING | 6 |
| 적용년월종료 | STRING | 6 |
| 수수료코드 | STRING | 10 |
| 수수료명 | STRING | 50 |
| 업적구간시작 | BIGDECIMAL | 20 |
| 업적구간종료 | BIGDECIMAL | 20 |
| 업적차월시작 | INT | 5 |
| 업적차월종료 | INT | 5 |
| 지급액 | BIGDECIMAL | 20 |
| 변경여부 | STRING | 10 |
| 본부명 | STRING | 50 |

## UI Components

### Labels (14)
- `st_STitle`: 수수료별 시책 기준지급율
- `stc_35`: 10
- `sta_cdAuthority00`: 적용년월
- `stc_02`: 15
- `sta_cdAuthority01`: 수수료종류
- `stc_04`: 15
- `stc_05`: 15
- `stc_06`: 15
- `stc_23`: 5
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_01`: 15
- `sta_dept`: 조직

### Input Controls (1)
- **Combo** (1): cbo_CommissionGbn

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 종료년월 | 적용년월종료 | @@@@-@@ |
| 2 | 수수료종류 | 수수료명 |  |
| 3 | 업적구간 | 업적구간시작 |  |
| 3 | 시작업적 | 업적구간시작 |  |
| 4 | 종료업적 | 업적구간종료 |  |
| 5 | 위촉차월구간 | 업적차월시작 |  |
| 5 | 시작차월 | 업적차월시작 |  |
| 6 | 종료차월 | 업적차월종료 |  |
| 7 | 지급액 | 지급액 |  |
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

## Validations (3)

- **[required]** `Base.isEmpty(aData[1].code)` → 등록할 지점을 선택하세요
- **[business]** `sComCD == '' \|\| sComCD == 'A'` → 등록할 [수수료종류]를 선택하세요
- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
