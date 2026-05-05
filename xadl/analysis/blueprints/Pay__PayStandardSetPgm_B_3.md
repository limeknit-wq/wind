# Pay\PayStandardSetPgm_B_3.xfdl

## API Calls (3)

**1. line 90** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 133** — callback: `fn_afterSave`
- args: `gbn=B3`
- inDatasets: ds_input=ds_list:U

**3. line 265** — callback: `fn_afterSearch1`
- args: `사용여부=Y`
- outDatasets: ds_dept=ds_output1

## DTOs (Datasets)

### `ds_dept` (3 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 사용여부 | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| gbn | STRING | 256 |
| CD_DEPT | STRING | 256 |
| ISRCORPCD | STRING | 256 |
| GB_FILTER | STRING | 256 |
| YYMM | STRING | 6 |

### `ds_list` (44 cols)

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 10 |
| CD_PAYTYPE | STRING | 10 |
| GB_FILTER | STRING | 20 |
| ISRCORPCD | STRING | 10 |
| BOJONG_CODE | STRING | 10 |
| KAPPLY_YYMM | STRING | 6 |
| 적용년월시작 | STRING | 6 |
| 적용년월종료 | STRING | 6 |
| RATE01 | BIGDECIMAL | 12 |
| RATE02 | BIGDECIMAL | 12 |
| RATE03 | BIGDECIMAL | 12 |
| RATE04 | BIGDECIMAL | 12 |
| RATE05 | BIGDECIMAL | 12 |
| RATE06 | BIGDECIMAL | 12 |
| RATE07 | BIGDECIMAL | 12 |
| RATE08 | BIGDECIMAL | 12 |
| RATE09 | BIGDECIMAL | 12 |
| RATE10 | BIGDECIMAL | 12 |
| RATE11 | BIGDECIMAL | 12 |
| RATE12 | BIGDECIMAL | 12 |
| RATE13 | BIGDECIMAL | 12 |
| RATE14 | BIGDECIMAL | 12 |
| RATE15 | BIGDECIMAL | 12 |
| RATE16 | BIGDECIMAL | 12 |
| RATE17 | BIGDECIMAL | 12 |
| RATE18 | BIGDECIMAL | 12 |
| RATE19 | BIGDECIMAL | 12 |
| RATE20 | BIGDECIMAL | 12 |
| RATE21 | BIGDECIMAL | 12 |
| RATE22 | BIGDECIMAL | 12 |
| RATE23 | BIGDECIMAL | 12 |
| RATE24 | BIGDECIMAL | 12 |
| RATE25 | BIGDECIMAL | 12 |
| RATE26 | BIGDECIMAL | 12 |
| RATE27 | BIGDECIMAL | 12 |
| RATE28 | BIGDECIMAL | 12 |
| RATE29 | BIGDECIMAL | 12 |
| RATE30 | BIGDECIMAL | 12 |
| RATE31 | BIGDECIMAL | 12 |
| RATE32 | BIGDECIMAL | 12 |
| RATE33 | BIGDECIMAL | 12 |
| RATE34 | BIGDECIMAL | 12 |
| RATE35 | BIGDECIMAL | 12 |
| RATE36 | BIGDECIMAL | 12 |

## UI Components

### Labels (14)
- `st_STitle`: 미유지 환수율
- `stc_15`: 10
- `stc_35`: 10
- `stc_02`: 15
- `stc_05`: 15
- `sta_FP`: 적용년월
- `stc_06`: 15
- `stc_04`: 15
- `sta_FP00`: 보험사
- `stc_40`: 15
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3
- `sta_FP00`: 필터
- `sta_dept`: 조직

### Input Controls (2)
- **Edit** (1): edt_filter
- **Combo** (1): cbo_Insure

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 종료년월 | 적용년월종료 | @@@@-@@ |
| 2 | 보험사 | ISRCORPCD |  |
| 3 | 보종 | BOJONG_CODE |  |
| 4 |  | RATE01 | 0.00 |
| 4 | 1회(%) | RATE01 | 0.00 |
| 5 | 1차년 환수 | RATE02 | 0.00 |
| 5 | 2회(%) | RATE02 | 0.00 |
| 6 | 3회(%) | RATE03 | 0.00 |
| 7 | 4회(%) | RATE04 | 0.00 |
| 8 | 5회(%) | RATE05 | 0.00 |
| 9 | 6회(%) | RATE06 | 0.00 |
| 10 | 7회(%) | RATE07 | 0.00 |
| 11 | 8회(%) | RATE08 | 0.00 |
| 12 | 9회(%) | RATE09 | 0.00 |
| 13 | 10회(%) | RATE10 | 0.00 |
| 14 | 11회(%) | RATE11 | 0.00 |
| 15 | 12회(%) | RATE12 | 0.00 |
| 16 | 2차년 환수 | RATE13 | 0.00 |
| 16 | 13회(%) | RATE13 | 0.00 |
| 17 | 14회(%) | RATE14 | 0.00 |
| 18 | 15회(%) | RATE15 | 0.00 |
| 19 | 16회(%) | RATE16 | 0.00 |
| 20 | 17회(%) | RATE17 | 0.00 |
| 21 | 18회(%) | RATE18 | 0.00 |
| 22 | 19회(%) | RATE19 | 0.00 |
| 23 | 20회(%) | RATE20 | 0.00 |
| 24 | 21회(%) | RATE21 | 0.00 |
| 25 | 22회(%) | RATE22 | 0.00 |
| 26 | 23회(%) | RATE23 | 0.00 |
| 27 | 24회(%) | RATE24 | 0.00 |
|  | 적용년월 | 적용년월시작 | @@@@-@@ |
|  | 시작년월 | 적용년월시작 | @@@@-@@ |

### Buttons (9)
- `btn_del`: **행삭제** → `btn_02_onclick`
- `btn_add`: **행추가** → `btn_01_onclick`
- `btn_copy`: **행복사** → `btn_03_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[business]** `dISR == ''` → 등록할 보험사를 선택하세요
- **[required]** `!Base.isEmpty(aData[0].code)&&Base.isEmpty(aData[2].code)` → 등록할 지점을 선택하세요
- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
