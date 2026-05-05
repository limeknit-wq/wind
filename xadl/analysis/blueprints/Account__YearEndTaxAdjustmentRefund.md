# Account\YearEndTaxAdjustmentRefund.xfdl

## API Calls (4)

**1. line 75** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" 년도="+sYear+" 송금상태="+sState`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 125** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 266** — callback: `fn_afterExcelMatchingData`
- outDatasets: ds_excelMatching=ds_out_excel

**4. line 483** — callback: `fn_afterSend`
- args: `"점포코드="+sDeptCd+" 년도="+sYear+" 송금상태="+sState`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list_tran=ds_output

## DTOs (Datasets)

### `ds_excelMatching` (12 cols)

| Column | Type | Size |
|---|---|---|
| 단축본부명 | STRING | 20 |
| 지사명 | STRING | 50 |
| 점포코드 | STRING | 10 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 직책코드 | STRING | 10 |
| 퇴직여부 | STRING | 1 |
| 주민번호 | STRING | 20 |
| 계좌번호 | STRING | 20 |
| 은행 | STRING | 30 |
| 예금주 | STRING | 30 |

### `ds_input` (1 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 송금상태 | STRING | 10 |

### `ds_list` (26 cols)

| Column | Type | Size |
|---|---|---|
| 년도 | STRING | 4 |
| 주민번호 | STRING | 13 |
| 환급세액소득세 | BIGDECIMAL | 20 |
| 환급세액지방소득세 | BIGDECIMAL | 20 |
| 환급세액농어촌특별세 | BIGDECIMAL | 20 |
| 수수료공제 | BIGDECIMAL | 9 |
| 본부 | STRING | 50 |
| 본부명 | STRING | 10 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 직책코드 | STRING | 10 |
| 퇴직여부 | STRING | 1 |
| 환급계 | BIGDECIMAL | 20 |
| 공제요청액 | BIGDECIMAL | 20 |
| 최종송금액 | BIGDECIMAL | 20 |
| 계좌번호 | STRING | 20 |
| 은행코드 | STRING | 10 |
| 예금주 | STRING | 30 |
| 공제사유 | STRING | 50 |
| 송금상태 | STRING | 10 |
| 더존코드 | STRING | 256 |
| 지점마감여부 | STRING | 256 |

### `ds_list_tran` (7 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 입금은행 | STRING | 30 |
| 입금계좌번호 | STRING | 20 |
| 입금액 | BIGDECIMAL | 20 |
| 내통장 | STRING | 42 |
| 받는통장 | STRING | 15 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (16)
- `sta_dept`: 조직
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_03`: 15
- `sta_cdAuthority00`: 년도
- `stc_02`: 15
- `stc_09`: 20
- `stc_17`: 15
- `sta_cdAuthority06`: 송금상태
- `stc_40`: 15
- `stc_23`: 5
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 계좌이체 신청 내역

### Input Controls (2)
- **Combo** (1): cbo_State
- **Radio** (1): Radio00

### Combo/Radio Options
- **cbo_State** (Combo): T=지급 | F=보류 | W=완료
- **Radio00** (Radio): A=보기 | B=닫기

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 주민번호 |  |  |
| 2 | 소득세 |  |  |
| 3 | 지방소득세 |  |  |
| 4 | 수수료 |  |  |
|  | 년도 |  |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 년도 | 년도 |  |
| 2 | 소속 | 본부명 |  |
| 2 | 본부명 | 본부명 |  |
| 3 | 지사명 | 지사명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 주민번호 | 주민번호 | expr:주민번호 == "" ? "" :"######-{#######}" |
| 6 | 사원번호 | 사원코드 |  |
| 7 | 성명 | 사원명 |  |
| 8 | 더존코드 | 더존코드 |  |
| 9 | 직책 | 직책코드 |  |
| 10 | 퇴직여부 | 퇴직여부 |  |
| 11 | 환급세액 | 환급세액소득세 |  |
| 11 | 소득세 | 환급세액소득세 |  |
| 12 | 지방소득세 | 환급세액지방소득세 |  |
| 13 | 농어촌특별세 | 환급세액농어촌특별세 |  |
| 14 | 환급계 | 환급계 |  |
| 15 | 공제요청액 | 공제요청액 |  |
| 16 | 수수료 | 수수료공제 |  |
| 17 | 최종송금액 | 최종송금액 |  |
| 18 | 계좌번호 | 계좌번호 |  |
| 19 | 은행 | 은행코드 |  |
| 20 | 예금주 | 예금주 |  |
| 21 | 공제사유 | 공제사유 |  |
| 22 | 송금상태 | 송금상태 |  |
|  | No |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 입금은행 | 입금은행 |  |
| 2 | 입금계좌번호 | 입금계좌번호 |  |
| 3 | 입금액 | 입금액 |  |
| 4 | 내통장 | 내통장 |  |
| 5 | 받는통장 | 받는통장 |  |
|  | NO | (expr) |  |

### Buttons (12)
- `btn_06`: **송금파일** → `fn_transfer`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_05`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_04`: **엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_01`: **행삭제** → `btn_01_onclick`
- `btn_02`: **보류 => 지급** → `fn_Batch`
- `btn_03`: **지급 => 완료** → `fn_Batch`

### Popups (1)
- `pdp_commonBtn`: url=``
