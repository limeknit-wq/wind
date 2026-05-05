# Company\PasswordManage.xfdl

## API Calls (2)

**1. line 55** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 102** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| 소속사업단 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 관리사원명 | STRING | 256 |
| 비밀번호 | STRING | 256 |
| 이전비밀번호 | STRING | 256 |
| 비번변경일자 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 수정사원코드 | STRING | 256 |
| 수정일자 | STRING | 256 |
| 최종수정자 | STRING | 256 |
| 일련번호 | STRING | 256 |

## UI Components

### Labels (11)
- `stc_40`: 15
- `stc_01`: 15
- `stc_02`: 10
- `stc_04`: 10
- `stc_16`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 사업단 비밀번호 관리
- `Static00`: 현재 비밀번호 : 
- `Static01`: 새 비밀번호 : 
- `Static02`: Static02
- `Static04`: 비밀번호 확인 : 

### Input Controls (2)
- **Edit** (2): edt_useNm, edt_useNm00

### UI ↔ Dataset Bindings (2)
- `Div00.edt_useNm.value` ↔ `ds_input2.계좌번호`
- `Div00.edt_useNm00.value` ↔ `ds_input2.계좌번호`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 관리사원코드 | 사원코드 |  |
| 2 | 관리사원 | 관리사원명 |  |
| 4 | 비밀번호 | 비밀번호 | expr:getRowType(currow) == Dataset.ROWTYPE_INSERT  ? '' : '{@@@@@@@@@@}' |
| 5 | 비번관리 | 비번조회 및 변경 |  |
| 6 | 비번 최종변경일자 | 비번변경일자 | yyyy-MM-dd hh:mm:ss |
| 7 | 최종수정자 | 최종수정자 |  |
|  | 소속사업단 | 사업단명 |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `Button00`: **저장** → `Div00_Button00_onclick`
- `Button01`: **닫기** → `Div00_Button01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
