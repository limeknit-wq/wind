# Pay\InsurePayList.xfdl

## API Calls (2)

**1. line 86** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 167** — callback: ``
- inDatasets: ds_input=ds_input
- outDatasets: ds_WSSCD=ds_output

## DTOs (Datasets)

### `ds_WSSCD` (3 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| NO_SORT | STRING | 256 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 20 |
| ACCYYMM | STRING | 12 |
| ISRCORPCD | STRING | 20 |
| PAYCHASU | STRING | 2 |
| CD_PAYTYPE | STRING | 20 |
| CD_SENDTYPE | STRING | 20 |

### `ds_list` (11 cols)

| Column | Type | Size |
|---|---|---|
| SEQNO | STRING | 20 |
| 본부명 | STRING | 50 |
| 점포명 | STRING | 50 |
| ACCYYMM | STRING | 6 |
| NM_PAYTYPE | STRING | 40 |
| YN_SEND | STRING | 40 |
| CD_COMPANY | STRING | 10 |
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 40 |
| PAYCHASU | STRING | 3 |
| WIL_PAYMENT | BIGDECIMAL | 20 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (23)
- `sta_dept`: 조직
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 보험사
- `stc_01`: 15
- `stc_03`: 15
- `sta_cdAuthority00`: 업적년월
- `stc_02`: 15
- `stc_09`: 20
- `stc_12`: 15
- `sta_cdAuthority04`: 지급성격
- `stc_16`: 15
- `stc_17`: 15
- `sta_cdAuthority06`: 송금형태
- `stc_05`: 15
- `stc_04`: 15
- `sta_cdAuthority01`: 지급차수
- `stc_11`: 15
- `stc_40`: 15
- `stc_03`: 3
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]

### Input Controls (4)
- **Combo** (4): cbo_type01, cbo_type02, cbo_count00, cbo_Insure

### Combo/Radio Options
- **cbo_count00** (Combo): 0=- 전체 - | 1=1 | 2=2 | 3=3 | 4=4 | 5=5 | 6=6 | 7=7 | 8=8 | 9=9 | 10=10 | 11=11 | 12=12 | 13=13 | 14=14 | 15=15

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 송금형태 | YN_SEND |  |
| 2 | 업적년월 | ACCYYMM | @@@@-@@ |
| 3 | 보험사 | ISRCORPNM |  |
| 4 | 지급성격 | NM_PAYTYPE |  |
| 5 | 본부명 | 본부명 |  |
| 6 | 점포명 | 점포명 |  |
| 7 | 지급차수 | PAYCHASU |  |
| 8 | 총수수료 | WIL_PAYMENT |  |
|  | No |  |  |

### Buttons (7)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
