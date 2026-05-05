# Pay\PayEtcDeductPolicy.xfdl

## API Calls (3)

**1. line 77** — callback: `fn_afterSearch`
- args: `"업적년월="	+ sDate		
		  + " 점포코드="	+ sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 118** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_list:U

**3. line 334** — callback: `fn_afterAllDelete`
- args: `"업적년월=" + delMonth
			  + " 등록사원코드=" + gv_userId`
- inDatasets: ds_input=

## DTOs (Datasets)

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (13 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 현금시책 | BIGDECIMAL | 20 |
| 유사수당 | BIGDECIMAL | 20 |
| 합계 | BIGDECIMAL | 20 |
| 소득세 | BIGDECIMAL | 20 |
| 주민세 | BIGDECIMAL | 20 |
| 세후지급공제 | BIGDECIMAL | 20 |
| 실지급액 | BIGDECIMAL | 20 |
| 비고 | STRING | 300 |
| 업적년월 | STRING | 256 |
| 일련번호 | BIGDECIMAL | 20 |
| 지사명 | STRING | 300 |

### `ds_sample` (10 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 현금시책 | BIGDECIMAL | 20 |
| 유사수당 | BIGDECIMAL | 20 |
| 합계 | BIGDECIMAL | 20 |
| 소득세 | BIGDECIMAL | 20 |
| 주민세 | BIGDECIMAL | 20 |
| 세후지급공제 | BIGDECIMAL | 20 |
| 실지급액 | BIGDECIMAL | 20 |
| 비고 | STRING | 300 |

## UI Components

### Labels (16)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_02`: 15
- `sta_collectSw`: 사원
- `stc_03`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_40`: 10
- `st_STitle`: 예외처리(시책)내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10

### Input Controls (2)
- **Edit** (2): edt_collectSw_cd, edt_collectSw_nm

### UI ↔ Dataset Bindings (2)
- `div_search.edt_collectSw_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_collectSw_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`grd_list00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 현금시책 | 현금시책 |  |
| 3 | 유사수당 | 유사수당 |  |
| 4 | 합계 | 합계 |  |
| 5 | 소득세 | 소득세 |  |
| 6 | 주민세 | 주민세 |  |
| 7 | 세후지급공제 | 세후지급공제 |  |
| 8 | 실지급액 | 실지급액 |  |
| 9 | 비고 | 비고 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 4 | 현금시책 | 현금시책 |  |
| 5 | 유사수당 | 유사수당 |  |
| 6 | 합계 | 합계 |  |
| 7 | 소득세 | 소득세 |  |
| 8 | 주민세 | 주민세 |  |
| 9 | 세후지급공제 | 세후지급공제 |  |
| 10 | 실지급액 | 실지급액 |  |
| 11 | 비고 | 비고 |  |
|  | 지사 | 지사명 |  |

### Buttons (12)
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_uploadExcel`: **예외처리(시책) 엑셀자료 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **엑셀양식 다운로드** → `btn_downExcel_onclick`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_allDel`: **일괄삭제** → `btn_allDel_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
