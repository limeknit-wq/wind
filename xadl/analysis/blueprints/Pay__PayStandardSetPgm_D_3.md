# Pay\PayStandardSetPgm_D_3.xfdl

## API Calls (2)

**1. line 92** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 150** — callback: `fn_afterSave`
- args: `gbn=D3`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| gbn | STRING | 10 |
| CD_DEPT | STRING | 256 |
| ISRCORPCD | STRING | 10 |
| YYMM | STRING | 10 |

### `ds_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 적용년월시작 | STRING | 6 |
| 적용년월종료 | STRING | 6 |
| 보험사코드 | STRING | 10 |
| 보종코드 | STRING | 10 |
| 조정율 | BIGDECIMAL | 12 |
| 보험사수정율 | BIGDECIMAL | 12 |
| 본부명 | STRING | 50 |
| 일련번호 | STRING | 100 |
| 변경여부 | STRING | 10 |
| 점포코드 | STRING | 10 |

## UI Components

### Labels (15)
- `st_STitle`: 보종별 조정율
- `stc_35`: 10
- `sta_cdAuthority00`: 적용년월
- `stc_02`: 15
- `sta_cdAuthority01`: 보험사
- `stc_04`: 15
- `stc_05`: 15
- `stc_06`: 15
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_23`: 10
- `stc_01`: 15
- `sta_dept`: 조직
- `st_STitle00`: (※적용년월 = 계약년월)

### Input Controls (1)
- **Combo** (1): cbo_Insure

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 종료년월 | 적용년월종료 | @@@@-@@ |
| 2 | 본부
 (정산단위조직) | 본부명 |  |
| 3 | 보험사 | 보험사코드 |  |
| 4 | 보종 | 보종코드 |  |
| 5 | 조정율(%) | 조정율 | 0.00 |
| 6 |  | 보험사수정율 | 0.00 |
|  | 적용년월 | 적용년월시작 | @@@@-@@ |
|  | 보험사 | 적용년월시작 | @@@@-@@ |
|  | 수정율(%) | 적용년월시작 | @@@@-@@ |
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
- **[business]** `sIScd == ''` → 등록할 보험사를 선택하세요
- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
