# Company\GoodsMaster.xfdl

## API Calls (5)

**1. line 88** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 137** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 295** — callback: `fn_afterSearch2`
- args: `"보험사코드="+sInsure+" 보종코드="+sBojong+" 보종상세코드="+sBOjongD`
- outDatasets: ds_insure=ds_output", ds_bojong=ds_output2", ds_bojongD=ds_output3

**4. line 342** — callback: `dwn_excel`
- outDatasets: ds_excel2=ds_output

**5. line 434** — callback: `fn_afterMatching`
- inDatasets: ds_input=ds_input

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

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 255 |
| 보종코드 | STRING | 255 |
| 상품명 | STRING | 255 |
| 상품코드 | STRING | 256 |
| 보험사상품코드 | STRING | 256 |

### `ds_insure` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 10 |
| NO_SORT | INT | 11 |

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 10 |
| 상품명 | STRING | 100 |
| 상품코드 | STRING | 10 |
| 보험사상품코드 | STRING | 256 |
| 보종코드 | STRING | 10 |
| 보종코드명 | STRING | 10 |
| 체크 | STRING | 256 |
| 상품대분류 | STRING | 256 |
| 상품중분류 | STRING | 256 |
| 상품소분류 | STRING | 256 |
| 사용유무 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (21)
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `stc_00`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 10
- `stc_06`: 10
- `stc_07`: 15
- `sta_matching_detail`: 상품등록이전에 올라간 계약건이 있을때,  상품분류를 맞춰준다
- `stc_08`: 15
- `sta_wonsusa00`: 상품명
- `sta_wonsusa01`: 보험사상품코드
- `stc_10`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3
- `st_STitle`: 상품(보종)관리
- `sta_wonsusa`: 보험사
- `sta_bohum`: 보험종목

### Input Controls (7)
- **Edit** (2): edt_pNM, edt_PCODE
- **Combo** (4): cbo_WSS, cbo_bohum, cbo_setBohum1, cbo_setBohum2
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 상품명 | 상품명 |  |
| 2 | 보종명 | 보종코드 |  |
| 3 | 보종상세 | 보종상세코드 |  |
|  | 원수사명 | 보험사코드 |  |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 원수사명 | 원수사명 |  |
| 2 |  |  |  |
| 3 | 보종명 | 보종명 |  |
| 4 |  |  |  |
| 5 | 보종상세 | 보종상세 |  |
|  |  |  |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 보험사코드 |  |
| 2 | 보험사상품코드 | 보험사상품코드 |  |
| 3 | 상품명 | 상품명 |  |
| 4 | 보종코드 | 보종코드 |  |
| 5 | 대분류 | 상품대분류 |  |
| 6 | 중분류 | 상품중분류 |  |
| 7 | 소분류 | 상품소분류 |  |
|  |  | 체크 |  |

### Buttons (13)
- `Button00`: **상품(보종)분류표**
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_ExcelUP`: **상품보종 엑셀자료 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btnApply`: **보종일괄적용** → `btnApply_onclick`
- `btn_matching`: **계약 : 상품미매칭 => 매칭처리** → `Matching`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(ds_list.getColumn(TrId,"보험사코드")) \|\| Base.isEmpty(ds_list.getColumn(` → 입력정보가 맞지 않습니다..!!, 확인후 다시 올려주세요!!
