# Community\MainInsuranceProductsPgm.xfdl

## API Calls (2)

**1. line 119** — callback: `fn_afterSearch`
- args: `MOD="+sMOD+" 파일조회여부=F`
- inDatasets: ds_input_MIP=ds_input

**2. line 168** — callback: `fn_afterSave`
- inDatasets: ds_input_MIP=ds_list:U

## DTOs (Datasets)

### `ds_cdParent` (2 cols)

| Column | Type | Size |
|---|---|---|
| 상품분류코드 | STRING | 10 |
| 상품분류명 | STRING | 100 |

### `ds_copy` (8 cols)

| Column | Type | Size |
|---|---|---|
| 상품분류코드 | STRING | 10 |
| 상품분류명 | STRING | 100 |
| 상위분류코드 | STRING | 10 |
| 표시순서 | BIGDECIMAL | 20 |
| 트리레벨 | INT | 11 |
| 폴더구분 | STRING | 1 |
| 상품특징 | STRING | 10000 |
| 사용유무 | STRING | 1 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 상품명 | STRING | 100 |
| 상품분류코드 | STRING | 10 |

### `ds_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 상품분류코드 | STRING | 10 |
| 상품분류명 | STRING | 100 |
| 상위분류코드 | STRING | 10 |
| 표시순서 | BIGDECIMAL | 20 |
| 트리레벨 | INT | 11 |
| 폴더구분 | STRING | 1 |
| 상품특징 | STRING | 10000 |
| 사용유무 | STRING | 1 |
| 등록사원 | STRING | 256 |
| 등록일자 | STRING | 256 |

### `ds_order` (1 cols)

| Column | Type | Size |
|---|---|---|
| 표시순서 | BIGDECIMAL | 20 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `stc_40`: 15
- `sta_cdParentSearch`: 상품명
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_00`: 3
- `Static02`: 주력상품리스트
- `stc_cdProgram`: 상품코드
- `stc_nmProgram`: 상품명
- `stc_cdParent`: 상위메뉴코드
- `stc_cdProgramGbn`: 폴더구분
- `stc_noDisplay`: 순서
- `stc_noLevel`: 레벨
- `stc_cdProgramGbn00`: 상품특징
- `Static00`: 주력상품 상세 등록
- `stc_01`: 15
- `stc_02`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (9)
- **Edit** (4): edt_ItemNM, edt_cdProgram, edt_nmProgram, edt_noLevel
- **Combo** (2): cbo_cdParent, cbo_cdProgramGbn
- **Radio** (1): Radio00
- **CheckBox** (1): chk_ynUse
- **MaskEdit** (1): mae_noDisplay

### Combo/Radio Options
- **Radio00** (Radio): 0=접기 | 1=열기

### UI ↔ Dataset Bindings (7)
- `div_detail.edt_cdProgram.value` ↔ `ds_list.상품분류코드`
- `div_detail.mae_noDisplay.value` ↔ `ds_list.표시순서`
- `div_detail.edt_noLevel.value` ↔ `ds_list.트리레벨`
- `div_detail.edt_nmProgram.value` ↔ `ds_list.상품분류명`
- `div_detail.chk_ynUse.value` ↔ `ds_list.사용유무`
- `div_detail.cbo_cdParent.value` ↔ `ds_list.상위분류코드`
- `div_detail.cbo_cdProgramGbn.value` ↔ `ds_list.폴더구분`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 등록자 | 등록사원 |  |
| 2 | 등록일자 | 등록일자 |  |
| 3 | 상품코드 | 상품분류코드 |  |
| 4 | 상위메뉴코드 | 상위분류코드 |  |
| 5 | 레벨 | 트리레벨 |  |
| 6 | 프로그램
 구분 | 폴더구분 |  |
| 7 | 사용
 유무 | 사용유무 |  |
| 8 | 순서 | 표시순서 |  |
|  | 상품명 | 상품분류명 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **수정** → `fn_edit`
- `btn_save`: **저장** → `fn_save`
- `btn_reg`: **등록** → `div_detail_btn_reg_onclick`
- `btn_03`: **행삭제** → `btn_03_onclick`
- `btn_02`: **행추가** → `btn_02_onclick`
- `btn_01`: **행삽입** → `btn_01_onclick`
- `btn_04`: **행복사** → `btn_04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
