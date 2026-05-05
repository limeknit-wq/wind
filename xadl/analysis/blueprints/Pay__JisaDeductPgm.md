# Pay\JisaDeductPgm.xfdl

## API Calls (5)

**1. line 132** — callback: `fn_afterSearch`
- args: `"업적년월="+sDateS+	
		 " 공제구분="+sGbn+  
		 " 점포코드="+sDeptCd+
		 " 사원코드="+fv_NO_EMP+
		 " 집계여부="+sSumGbn`
- outDatasets: ds_list=ds_output

**2. line 219** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 412** — callback: `fn_afterCheck`
- inDatasets: ds_input=ds_input
- outDatasets: ds_close=ds_output

**4. line 478** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_close:U

**5. line 556** — callback: `fn_afterdetail`
- args: `"업적년월="+strYYMM+	
		 " 항목명="+ColumnName+  
		 " 점포코드="+strDeptCD`
- outDatasets: ds_detail=ds_deduct_output

## DTOs (Datasets)

### `ds_close` (2 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 256 |
| YN_CLOSE | STRING | 256 |

### `ds_detail` (7 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 공제항목명 | STRING | 256 |
| 본점명 | STRING | 256 |
| 점포명 | STRING | 256 |
| 공제구분 | STRING | 256 |
| 공제금액 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 공제구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 집계여부 | STRING | 256 |

### `ds_list` (2 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 점포명 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (15)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_01`: 15
- `stc_02`: 15
- `sta_cdAuthority00`: 공제구분
- `stc_03`: 15
- `stc_40`: 15
- `st_STitle`: 지사공제내역
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): 1=기타공제1(세전) | 2=기타공제2(세후) | 3=전체

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 |  |
| 2 | 점포명 | 점포명 |  |
|  | No |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 공제항목명 | 공제항목명 |  |
| 2 | 본점명 | 본점명 |  |
| 3 | 점포명 | 점포명 |  |
| 4 | 공제구분 | 공제구분 |  |
| 5 | 공제금액 | 공제금액 |  |
| 6 | 적요 | 비고 |  |
|  | 업적년월 | 업적년월 |  |

### Buttons (12)
- `btn_03`: **공제집계** → `div_search_btn_03_onclick`
- `btn_04`: **집계삭제** → `div_search_btn_04_onclick`
- `btn_search`: **조회** → `fn_search`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `ErrorCode > -1` → 정상 처리후 재조회 합니다.
