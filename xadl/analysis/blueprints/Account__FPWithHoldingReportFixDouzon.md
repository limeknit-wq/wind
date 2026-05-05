# Account\FPWithHoldingReportFixDouzon.xfdl

## API Calls (4)

**1. line 77** — callback: `fn_afterSearch`
- args: `"시작년월="+sDate_S+" 종료년월="+sDate_E`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 181** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 345** — callback: `fn_afterExcelSave`
- args: `"NO_EMP="+gv_userId`
- inDatasets: ds_excel=ds_excel:A

**4. line 391** — callback: `fn_afterAllDel`
- args: `"시작년월="+sDate_S+" 종료년월="+sDate_E`

## DTOs (Datasets)

### `ds_date` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종작업일자 | STRING | 8 |

### `ds_excel` (9 cols)

| Column | Type | Size |
|---|---|---|
| EARNER_NM | STRING | 256 |
| REG_NO | STRING | 256 |
| WOLDO | STRING | 256 |
| PAY_DATE | STRING | 256 |
| PAYMENT | STRING | 256 |
| TAX_RATE | STRING | 256 |
| TAX | STRING | 256 |
| LOCAL_TAX | STRING | 256 |
| ACT_PAYMENT | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 사원명 | STRING | 30 |
| 주민번호 | STRING | 13 |

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| IDX | STRING | 20 |
| EARNER_NM | STRING | 255 |
| REG_NO | STRING | 255 |
| WOLDO | STRING | 255 |
| PAY_DATE | STRING | 255 |
| PAYMENT | STRING | 255 |
| TAX_RATE | STRING | 255 |
| TAX | STRING | 255 |
| LOCAL_TAX | STRING | 255 |
| ACT_PAYMENT | STRING | 255 |
| BIGO | STRING | 255 |
| REG_DATE | STRING | 255 |
| REG_NO_EMP | STRING | 255 |
| MOD_DATE | STRING | 255 |
| MOD_NO_EMP | STRING | 255 |
| STATUS_CD | STRING | 255 |

## UI Components

### Labels (16)
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `sta_wonsusa`: 귀속년월
- `stc_05`: 10
- `stc_00`: 15
- `sta_FP`: 소득자명
- `stc_03`: 15
- `stc_02`: 15
- `sta_FP00`: 주민번호
- `stc_04`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_40`: 15
- `st_STitle`: 신고자료 내역
- `stc_23`: 5

### Input Controls (2)
- **Edit** (2): edt_FPnm, edt_RegNo

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 주민등록번호 |  |  |
| 2 | 귀속년월 |  |  |
| 3 | 지급년월일 |  |  |
| 4 | 지급액 |  |  |
| 5 | 세율(%) |  |  |
| 6 | 소득세 |  |  |
| 7 | 지방소득세 |  |  |
| 8 | 차인지급액 |  |  |
|  | 소득자명 |  |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소득자명 | EARNER_NM |  |
| 2 | 주민등록번호 | REG_NO | ######-####### |
| 3 | 귀속년월 | WOLDO | yyyy-MM |
| 4 | 지급년월일 | PAY_DATE | yyyy-MM-dd |
| 5 | 지급액 | PAYMENT |  |
| 6 | 세율(%) | TAX_RATE |  |
| 7 | 소득세 | TAX |  |
| 8 | 지방소득세 | LOCAL_TAX | expr:NO_RES==''? '':'######-#######' |
| 9 | 차인지급액 | ACT_PAYMENT |  |
| 10 | 비고 | BIGO |  |
|  | No |  |  |

### Buttons (12)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_03`: **신고자료 엑셀 업로드** → `btn_03_onclick`
- `btn_04`: **엑셀양식 다운로드** → `btn_04_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_05`: **전체삭제** → `btn_05_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
