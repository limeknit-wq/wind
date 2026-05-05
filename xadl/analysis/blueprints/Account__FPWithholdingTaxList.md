# Account\FPWithholdingTaxList.xfdl

## API Calls (3)

**1. line 47** — callback: `fn_afterSearch`
- args: `"ACCYYMM="+sDate`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 69** — callback: ``
- args: `"ACCYYMM="+sDate`
- inDatasets: ds_input=ds_input, ds_input_excel=ds_input
- outDatasets: ds_excel=ds_output_excel

**3. line 120** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_excel` (8 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| CD_COMPANY | STRING | 10 |
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 주소 | STRING | 200 |
| 원천징수신고액 | BIGDECIMAL | 20 |
| 세금_원천징수 | BIGDECIMAL | 20 |

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 10 |

### `ds_list` (5 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| CD_COMPANY | STRING | 10 |
| 점포명 | STRING | 50 |
| WTHOLD_AMOUNT | BIGDECIMAL | 20 |
| TAX_AMOUNT | BIGDECIMAL | 20 |

## UI Components

### Labels (13)
- `stc_40`: 15
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `sta_wonsusa`: 업적년월
- `stc_05`: 10
- `stc_00`: 15
- `sta_wonsusa00`: 조직
- `stc_02`: 15
- `stc_23`: 5
- `st_STitle`: 지사 원수사별 출금내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사 | 점포명 |  |
| 2 | 원천징수신고액 | WTHOLD_AMOUNT |  |
| 3 | 세금(원천징수) | TAX_AMOUNT |  |
|  | 업적년월 | ACCYYMM | @@@@-@@ |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 점포코드 | CD_COMPANY |  |
| 2 | 지점 | 점포명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 주소 | 주소 |  |
| 6 | 원천징수신고액 | 원천징수신고액 |  |
| 7 | 세금_원천징수 | 세금_원천징수 |  |
|  | 업적년월 | ACCYYMM | ####-## |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규**
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
