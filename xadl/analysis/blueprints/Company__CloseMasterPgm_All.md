# Company\CloseMasterPgm_All.xfdl

## API Calls (6)

**1. line 94** — callback: ``
- inDatasets: ds_input_CMP=ds_input_IC
- outDatasets: ds_closeAll=ds_output_CMP

**2. line 141** — callback: `fn_afterSave`
- args: `구분=i 조회년월=`
- inDatasets: ds_input_CMP=ds_closeAll:U

**3. line 253** — callback: `fn_afterSearch2`
- inDatasets: ds_input=ds_input
- outDatasets: ds_close_list=ds_output

**4. line 310** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_input2:U

**5. line 372** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_input2:U

**6. line 427** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_input2:U

## DTOs (Datasets)

### `ds_closeAll` (9 cols)

| Column | Type | Size |
|---|---|---|
| 마감아이디 | STRING | 256 |
| 업적년월 | STRING | 6 |
| 조직마감 | STRING | 256 |
| 인사마감 | STRING | 256 |
| 수수료마감 | STRING | 256 |
| 비고 | STRING | 500 |
| 등록일 | STRING | 256 |
| 수정자 | STRING | 256 |
| 수정일 | STRING | 256 |

### `ds_close_list` (17 cols)

| Column | Type | Size |
|---|---|---|
| 항목아이디 | STRING | 10 |
| 마감아이디 | STRING | 10 |
| 업적년월 | STRING | 6 |
| 마감항목 | STRING | 256 |
| 마감항목명 | STRING | 256 |
| 마감여부 | STRING | 1 |
| 비고 | STRING | 500 |
| 마감해제사원명 | STRING | 256 |
| 마감해제일 | STRING | 256 |
| 등록일 | STRING | 256 |
| 수정자 | STRING | 256 |
| 수정일 | STRING | 256 |
| 마감처리 | STRING | 256 |
| 마감여부버튼 | STRING | 256 |
| 마감해제 | STRING | 256 |
| 마감해제버튼 | STRING | 256 |
| 이관일자 | STRING | 256 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 20 |
| 마감아이디 | STRING | 12 |
| 업적년월 | STRING | 10 |

### `ds_input2` (6 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 20 |
| 항목아이디 | STRING | 10 |
| 마감아이디 | STRING | 12 |
| 업적년월 | STRING | 10 |
| 마감항목 | STRING | 10 |
| 해지구분 | STRING | 1 |

### `ds_input_IC` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 20 |
| 조회년도 | STRING | 12 |

### `ds_insaClose` (7 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| GBN | STRING | 10 |
| DATE_S | STRING | 8 |
| YN_CLOSE | STRING | 1 |
| 등록자코드 | STRING | 10 |
| 등록자 | STRING | 30 |
| 등록일자 | DATETIME | 23 |

### `ds_yn` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

## UI Components

### Labels (9)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `sta_cdParentSearch`: 마감년도
- `stc_00`: 15
- `stc_01`: 15
- `stc_02`: 15

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 마감항목 | 마감항목명 |  |
| 2 | 마감여부 | 마감여부 |  |
| 3 | 마감처리 | 마감처리 |  |
| 4 | 마감처리자 | 수정자 |  |
| 5 | 최종처리일자 | 수정일 |  |
| 6 | 최초등록일 | 등록일 |  |
| 7 | 마감해제 | 마감해제 |  |
| 8 | 마감해제사원 | 마감해제사원명 |  |
| 9 | 마감해제작업일 | 마감해제일 |  |
| 10 | 인터페이스 | (expr) |  |
| 11 | 인터페이스 이관일자 | 이관일자 |  |
|  | 업적년월 | 업적년월 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 |  |
| 2 | 최초등록일 | 등록일 |  |
|  | 마감아이디 | 마감아이디 |  |

### Buttons (8)
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `ds_insaClose.rowcount == 0` → 조회된 데이터가 없습니다.\n\n전월 데이터를 불러옵니다.
