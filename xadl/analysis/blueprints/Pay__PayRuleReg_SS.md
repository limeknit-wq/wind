# Pay\PayRuleReg_SS.xfdl

## API Calls (3)

**1. line 107** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: objDs.name+"=ds_output"

**2. line 215** — callback: `fn_afterSave`
- args: `"업무구분="+workGbn`
- inDatasets: ds_input="+objDs.name+":U

**3. line 517** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_input_del:U

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업무구분 | STRING | 255 |
| 업적년월 | STRING | 10 |
| 보험사코드 | STRING | 15 |
| 지급대상사원코드 | STRING | 15 |
| 계약대상사원코드 | STRING | 15 |

### `ds_input_del` (1 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |

### `ds_insurerPayoutRate` (10 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 8 |
| 사업단코드 | STRING | 15 |
| 보험사코드 | STRING | 15 |
| 상품구분 | STRING | 30 |
| 사원코드 | STRING | 15 |
| 지급율01 | STRING | 256 |
| 지급율15 | STRING | 256 |
| 지급율16 | STRING | 256 |
| 지급율17 | STRING | 256 |
| 비고 | STRING | 500 |

### `ds_payee` (5 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 8 |
| 사업단코드 | STRING | 15 |
| 지급대상사원코드 | STRING | 15 |
| 계약대상사원코드 | STRING | 15 |
| 비고 | STRING | 500 |

### `ds_payeeEx` (5 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 8 |
| 사업단코드 | STRING | 15 |
| 지급대상사원코드 | STRING | 15 |
| 계약대상사원코드 | STRING | 15 |
| 비고 | STRING | 500 |

## UI Components

### Labels (18)
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority`: 업적년월
- `stc_01`: 15
- `stc_02`: 15
- `sta_cdAuthority00`: 보험사
- `sta_gbnDt00`: 계약대상사원 
- `sta_gbnDt03`: 지급대상사원
- `stc_15`: 10
- `sta_gbn`: 조직
- `stc_03`: 20
- `stc_04`: 10
- `stc_05`: 15
- `sta_cdAuthority01`: ※업적년월 기준 전체 삭제 가능합니다
- `sta_gridListCntL`: [총 <b v='true'>0</b> 건]
- `sta_gridListCntR`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (5)
- **Edit** (4): edit_empNoCm, edit_empNmCm, edit_empNoPayee, edit_empNmPayee
- **Combo** (1): cbo_WSS

### Grid Columns

**`exGrid_insurerPayoutRate` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단코드 | 사업단코드 |  |
| 2 | 보험사코드 | 보험사코드 |  |
| 3 | 상품구분 |  |  |
| 4 | 사원코드 |  |  |
| 5 | 지급율01 | 지급율01 | ##0.00 |
| 6 | 지급율15 | 지급율15 | ##0.00 |
| 7 | 지급율16 | 지급율16 | ##0.00 |
| 8 | 지급율17 | 지급율17 | ##0.00 |
| 9 | 비고 | 비고 |  |
|  | 업적년월 | 업적년월 |  |

**`exGrid_payee` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단코드 | 사업단코드 |  |
| 2 | 지급대상사원코드 | 지급대상사원코드 |  |
| 3 | 계약대상사원코드 | 계약대상사원코드 |  |
| 4 | 비고 | 비고 |  |
|  | 업적년월 | 업적년월 |  |

**`exGrid_payee_ex` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단코드 | 사업단코드 |  |
| 2 | 지급대상사원코드 | 지급대상사원코드 |  |
| 3 | 계약대상사원코드 | 계약대상사원코드 |  |
| 4 | 비고 | 비고 |  |
|  | 업적년월 | 업적년월 |  |

### Buttons (15)
- `btn_initCollectSwCm`: **..** → `div_search_btn_initCollectSwCm_onclick`
- `btn_initCollectSwPayee`: **..** → `div_search_btn_initCollectSwPayee_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_add_l`: **행추가** → `btn_add_onclick`
- `btn_del_l`: **행삭제** → `btn_del_onclick`
- `btn_add_r`: **행추가** → `btn_add_onclick`
- `btn_del_r`: **행삭제** → `btn_del_onclick`
- `btn_del_all_monthyear`: **전체삭제 ** → `btn_del_all_monthyear_onclick`
- `btn_ExcelUP`: **대상사원관리 엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(sYearMonth)` → 업적년월을 선택하세요.
