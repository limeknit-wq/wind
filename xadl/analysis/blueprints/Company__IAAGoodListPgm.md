# Company\IAAGoodListPgm.xfdl

## API Calls (3)

**1. line 59** — callback: `fn_afterSearch`
- args: `구분=s`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 75** — callback: `fn_afterInusure`
- outDatasets: ds_insure=ds_out_insure

**3. line 113** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_byn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 값 | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 보험사 | STRING | 50 |
| 상품명 | STRING | 200 |
| 조회기준일 | STRING | 26 |
| 시작일자 | STRING | 10 |
| 종료일자 | STRING | 10 |

### `ds_insure` (2 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |

### `ds_iyeol` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 값 | STRING | 256 |

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| SEQ | STRING | 20 |
| 상품코드 | STRING | 256 |
| 보험사명 | STRING | 50 |
| 상품명 | STRING | 300 |
| 대분류 | STRING | 50 |
| 중분류 | STRING | 50 |
| 변액여부 | STRING | 50 |
| 유니버셜여부 | STRING | 50 |
| 금리방식 | STRING | 100 |
| 구분상세A | STRING | 100 |
| 구분상세B | STRING | 100 |
| 판매시작일 | STRING | 10 |
| 판매종료일 | STRING | 10 |
| IAA_변경일자 | STRING | 10 |
| 비고 | STRING | 256 |

### `ds_uni` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 값 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (16)
- `stc_09`: 20
- `stc_35`: 10
- `stc_04`: 10
- `sta_FP`: 조회기준
- `stc_05`: 15
- `stc_02`: 10
- `sta_dept00`: 보험사
- `stc_00`: 20
- `stc_03`: 15
- `stc_10`: 15
- `sta_dept03`: 상품검색
- `stc_11`: 15
- `stc_01`: 10
- `Static02`: 보험사 상품조회
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (3)
- **Edit** (1): Edit00
- **Combo** (2): cbo_gubun, cbo_insure

### Combo/Radio Options
- **cbo_gubun** (Combo): 10=최근변경일 | 20=판매시작일 | 30=판매종료일 | 40=상품사용일

### UI ↔ Dataset Bindings (3)
- `div_search.cbo_gubun.value` ↔ `ds_input.조회기준일`
- `div_search.cbo_insure.value` ↔ `ds_input.보험사`
- `div_search.Edit00.value` ↔ `ds_input.상품명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 보험사명 |  |
| 2 | 상품명 | 상품명 |  |
| 3 | 비교
 안내표 |  |  |
| 4 | 대분류 | 대분류 |  |
| 5 | 중분류 | 중분류 |  |
| 6 | 구분상세A | 구분상세A |  |
| 7 | 구분상세B | 구분상세B |  |
| 8 | 변액여부 | 변액여부 |  |
| 9 | 유니버셜여부 | 유니버셜여부 |  |
| 10 | 금리방식 | 금리방식 |  |
| 11 | 판매시작일 | 판매시작일 |  |
| 12 | 판매종료일 | 판매종료일 |  |
| 13 | (협회)변경일자 | IAA_변경일자 |  |
| 14 | 비고 | 비고 |  |
|  | NO |  |  |

### Buttons (9)
- `Button00`: **..** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
