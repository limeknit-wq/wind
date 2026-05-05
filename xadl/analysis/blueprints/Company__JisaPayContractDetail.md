# Company\JisaPayContractDetail.xfdl

## API Calls (5)

**1. line 57** — callback: `fn_afterSearch`
- args: `"MOD="			+ "M"
		+ " CL_CODE="	+ fv_Status_CD
		+ " 구분="		+ fv_Status_NM`
- outDatasets: ds_master=ds_output

**2. line 131** — callback: `fn_afterSave`
- args: `"gbn=" + sDsGbn`

**3. line 247** — callback: ``

**4. line 294** — callback: `fn_afterSearch`
- args: `"MOD="			+ "DT"
		+ " 구분="		+ fv_Status_NM
		+ " 원수사="	+ gbnWWS
		+ " 계약상태="	+ gbnCD`
- outDatasets: ds_detail=ds_output

**5. line 323** — callback: `fn_afterSearch`
- args: `"계악상태2="+detailGbnCD`
- inDatasets: ds_input=ds_input
- outDatasets: ds_conStateDetail=ds_output2

## DTOs (Datasets)

### `ds_WSSCD` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| NO_SORT | STRING | 256 |

### `ds_conStateDetail` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_detail` (8 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 20 |
| 보험사코드 | STRING | 10 |
| 구분 | STRING | 20 |
| 원수사계약상태 | STRING | 100 |
| 계약상태 | STRING | 10 |
| 계약상세 | STRING | 50 |
| 비고 | STRING | 200 |
| 담당자 | STRING | 10 |

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 계악상태태 | STRING | 256 |

### `ds_master` (7 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 10 |
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| YN_USE | STRING | 1 |
| NUM_RELATION1 | BIGDECIMAL | 20 |
| NUM_RELATION2 | STRING | 20 |
| NO_SORT | INT | 11 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (14)
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `sta_wonsusa`: 보험사
- `stc_05`: 10
- `stc_00`: 15
- `sta_wonsusa00`: 구분
- `stc_02`: 15
- `stc_40`: 15
- `stc_02`: 3
- `Static02`: 분류
- `stc_00`: 3
- `Static00`: 상세정보
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (2)
- **Combo** (1): cbo_WSS
- **Radio** (1): rdo_status

### Combo/Radio Options
- **rdo_status** (Radio): IS139=계약 | IS39=납방 | IS74=수수료

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 분류명 | NM_CODE |  |
| 2 | 순서 | NO_SORT |  |
|  | 분류코드 | CD_CODE |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 상세상태 | 계약상세 |  |
| 2 | 비고 | 비고 |  |
| 3 | 담당자 | 담당자 |  |
|  | 원수사계약상태 | 원수사계약상태 |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규**
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **행추가** → `fn_addBtn`
- `btn_04`: **행삭제** → `fn_delBtn`
- `btn_01`: **행추가** → `fn_addBtn`
- `btn_02`: **행삭제** → `fn_delBtn`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `ds_detail.rowcount != 0` → 상세에 데이터가 있습니다.
