# Account\FPWithHoldingReportFix.xfdl

## API Calls (2)

**1. line 77** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" 시작년월="+sDate_S+" 종료년월="+sDate_E`
- inDatasets: ds_input=ds_input, ds_input_t=ds_input
- outDatasets: ds_list=ds_output, ds_date=ds_output_t

**2. line 123** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_date` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종작업일자 | STRING | 8 |

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 30 |

### `ds_list` (27 cols)

| Column | Type | Size |
|---|---|---|
| SEQNO | STRING | 20 |
| ACCYYMM | STRING | 6 |
| CD_COMPANY | STRING | 10 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| CD_BRANCH | STRING | 10 |
| NM_BRANCH | STRING | 50 |
| NM_REGISTER | STRING | 50 |
| NO_EMP | STRING | 10 |
| NM_EMP | STRING | 30 |
| NO_RES | STRING | 20 |
| 퇴직여부 | STRING | 1 |
| 퇴직일자 | STRING | 1 |
| 직책코드 | STRING | 10 |
| 등록여부 | STRING | 1 |
| 협회최소한번등록여부 | STRING | 1 |
| ADDRESS | STRING | 100 |
| TOTALAMT | BIGDECIMAL | 20 |
| FIX_AMOUNT | BIGDECIMAL | 20 |
| ETC_MEMO | STRING | 50 |
| 더존코드 | STRING | 50 |
| 인원 | STRING | 1 |
| 상이여부 | STRING | 1 |
| 마감여부 | STRING | 1 |

## UI Components

### Labels (15)
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `sta_wonsusa`: 업적년월
- `stc_05`: 10
- `stc_00`: 15
- `sta_wonsusa00`: 조직
- `stc_02`: 15
- `stc_23`: 5
- `stc_03`: 15
- `sta_FP`: 사원명
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_40`: 15
- `st_STitle`: 신고자료 내역

### Input Controls (2)
- **Edit** (2): edt_FPnm, Edit00

### UI ↔ Dataset Bindings (1)
- `Edit00.value` ↔ `ds_date.최종작업일자`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | ACCYYMM | EXPR(getRowLevel(currow)>0 ? "":"yyyy-MM") |
| 2 | 본부 | 본부명 |  |
| 3 | 점포명 | NM_REGISTER |  |
| 4 | 인원 | 인원 |  |
| 5 | 사번 | NO_EMP |  |
| 6 | 성명 | NM_EMP |  |
| 7 | 직책 | 직책코드 |  |
| 8 | 주민번호 | NO_RES | expr:NO_RES==''? '':'######-#######' |
| 9 | 주소 | ADDRESS |  |
| 10 | 확정금액 | FIX_AMOUNT |  |
| 11 | 비고 (입력가능) | ETC_MEMO |  |
| 12 | 더존코드 | 더존코드 |  |
|  | No |  |  |

### Buttons (8)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
