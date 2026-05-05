# Account\PayEtcDeductMaster.xfdl

## API Calls (5)

**1. line 67** — callback: `fn_afterSearch`
- args: `"업적년월="+sDate+" 항목구분="+sGbn`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 116** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 270** — callback: `fn_afterSearch2`
- args: `"보험사코드="+sInsure+" 보종코드="+sBojong+" 보종상세코드="+sBOjongD`
- outDatasets: ds_insure=ds_output", ds_bojong=ds_output2", ds_bojongD=ds_output3

**4. line 317** — callback: `dwn_excel`
- outDatasets: ds_excel2=ds_output

**5. line 365** — callback: `fn_afterSave`
- args: `"업적년월="+sDate`

## DTOs (Datasets)

### `ds_bojong` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 10 |
| NO_SORT | INT | 11 |

### `ds_bojongD` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 10 |
| NO_SORT | INT | 11 |

### `ds_excel` (4 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 보종상세코드 | STRING | 256 |

### `ds_excel2` (3 cols)

| Column | Type | Size |
|---|---|---|
| 원수사명 | STRING | 255 |
| 보종명 | STRING | 255 |
| 보종상세 | STRING | 255 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 255 |
| 보종코드 | STRING | 255 |
| 상품명 | STRING | 255 |

### `ds_insure` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 10 |
| NO_SORT | INT | 11 |

### `ds_list` (6 cols)

| Column | Type | Size |
|---|---|---|
| 항목코드 | STRING | 10 |
| 업적년월 | STRING | 100 |
| 지급일자 | STRING | 10 |
| 항목구분 | STRING | 10 |
| 수당항목명 | STRING | 256 |
| 비고 | STRING | 256 |

## UI Components

### Labels (15)
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `stc_00`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 10
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `stc_23`: 5
- `st_STitle`: 예외처리 지급 항목관리
- `sta_wonsusa`: 지급년월
- `sta_bohum`: 항목구분

### Input Controls (1)
- **Combo** (1): cbo_gbn

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급년월 | 업적년월 |  |
| 2 | 지급일자 | 지급일자 |  |
| 3 | 항목구분 | 항목구분 |  |
| 4 | 지급공제항목명 | 수당항목명 |  |
| 5 | 비고 | 비고 |  |
|  | 항목코드 | 항목코드 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_04`: **행삽입** → `btn_04_onclick`
- `btn_03`: **전월 자동복사** → `btn_03_onclick`
- `btn_genJisa`: **지사용항목추가** → `btn_genJisa_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(ds_list.getColumn(TrId,"보험사코드")) \|\| Base.isEmpty(ds_list.getColumn(` → 입력정보가 맞지 않습니다..!!, 확인후 다시 올려주세요!!
