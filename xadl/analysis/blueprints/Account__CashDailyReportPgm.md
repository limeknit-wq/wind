# Account\CashDailyReportPgm.xfdl

## API Calls (2)

**1. line 95** — callback: `fn_afterSearch`
- args: `"TABINDEX="+TabGbn+" 시작일자="+sDateS+" 종료일자="+sDateE`
- inDatasets: ds_input=ds_input
- outDatasets: dsGbn+"=ds_output"

**2. line 157** — callback: `fn_afterSave`
- args: `"TABINDEX="+TabGbn`

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 내용 | STRING | 100 |
| 거래처 | STRING | 100 |
| 비고 | STRING | 100 |
| 수입 | STRING | 30 |
| 지출 | STRING | 30 |
| 항목 | STRING | 60 |

### `ds_tab00` (11 cols)

| Column | Type | Size |
|---|---|---|
| DT_ENTRY | STRING | 8 |
| NM_ITEM | STRING | 30 |
| NM_SUMMARY | STRING | 30 |
| NM_CUSTOMER | STRING | 50 |
| IM_AMOUNT | BIGDECIMAL | 20 |
| EX_AMOUNT | BIGDECIMAL | 20 |
| BIGO | STRING | 50 |
| SEQNO | STRING | 20 |
| CD_ACC_D | STRING | 10 |
| CD_ACC_C | STRING | 10 |
| 엑셀 | STRING | 1 |

### `ds_tab01` (9 cols)

| Column | Type | Size |
|---|---|---|
| DT_ENTRY | STRING | 8 |
| ACCOUNTNUM | STRING | 20 |
| BANKNAME | STRING | 30 |
| DEPOSIT_KIND | STRING | 20 |
| PRE_BALANCE | BIGDECIMAL | 20 |
| IM_AMOUNT | BIGDECIMAL | 20 |
| EX_AMOUNT | BIGDECIMAL | 20 |
| CUR_BALANCE | BIGDECIMAL | 20 |
| 엑셀 | STRING | 1 |

### `ds_tab02` (9 cols)

| Column | Type | Size |
|---|---|---|
| DT_ENTRY | STRING | 8 |
| NM_SUMMARY | STRING | 30 |
| NM_CUSTOMER | STRING | 50 |
| IM_EXPECT | BIGDECIMAL | 20 |
| EX_EXPECT | BIGDECIMAL | 20 |
| BIGO | STRING | 50 |
| SEQNO | STRING | 20 |
| YN_FINISH | STRING | 1 |
| 엑셀 | STRING | 1 |

### `ds_tab03` (3 cols)

| Column | Type | Size |
|---|---|---|
| NM_ITEM | STRING | 30 |
| IM_AMOUNT | BIGDECIMAL | 20 |
| EX_AMOUNT | BIGDECIMAL | 20 |

## UI Components

### Labels (28)
- `stc_09`: 20
- `stc_35`: 10
- `sta_date`: 거래처
- `stc_03`: 15
- `stc_05`: 15
- `sta_FP`: 비고
- `stc_00`: 15
- `stc_06`: 10
- `stc_04`: 5
- `stc_07`: 20
- `sta_dept`: 입력일자
- `stc_01`: 15
- `stc_02`: 15
- `sta_dept00`: 내용
- `stc_08`: 15
- `stc_10`: 15
- `sta_dept01`: 수입
- `stc_11`: 15
- `stc_12`: 15
- `sta_dept02`: 지출
- `stc_13`: 15
- `stc_14`: 15
- `sta_dept03`: 항목
- `stc_15`: 15
- `stc_40`: 15
- `stc_23`: 5
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3

### Input Controls (6)
- **Edit** (6): Edt_content, Edt_income, Edt_customer, Edt_bigo, Edt_expens, Edt_item

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 입력일자 | NM_ITEM |  |
| 1 | 입력일자 | NM_ITEM |  |
| 1 | 입력일자 | NM_ITEM |  |
| 1 | 항목 | NM_ITEM |  |
| 2 | 항목 | IM_AMOUNT |  |
| 2 | 계좌번호 | IM_AMOUNT |  |
| 2 | 내용 | IM_AMOUNT |  |
| 2 | 수입 | IM_AMOUNT |  |
| 3 | 내용 | EX_AMOUNT |  |
| 3 | 은행명 | EX_AMOUNT |  |
| 3 | 고객처명 | EX_AMOUNT |  |
| 3 | 지출 | EX_AMOUNT |  |
| 4 | 거래처명 | IM_EXPECT |  |
| 4 | 예금종류 | IM_EXPECT |  |
| 4 | 수입 | IM_EXPECT |  |
| 5 | 수입 | EX_EXPECT |  |
| 5 | 전일잔고 | EX_EXPECT |  |
| 5 | 지출 | EX_EXPECT |  |
| 6 | 지출 | BIGO |  |
| 6 | 수입 | BIGO |  |
| 6 | 비고 | BIGO |  |
| 7 | 비고 | YN_FINISH |  |
| 7 | 지출 | YN_FINISH |  |
| 7 | 완료여부 | YN_FINISH |  |
| 8 | 차변계정 | CUR_BALANCE |  |
| 8 | 금일잔고 | CUR_BALANCE |  |
| 9 | 대변계정 | CD_ACC_D |  |
|  | No |  |  |
|  | No |  |  |
|  | No |  |  |
|  | No |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 입출금일자 |  |  |
| 2 | 항목명 |  |  |
| 3 | 내용 |  |  |
| 4 | 거래처명 |  |  |
| 5 | 수입 |  |  |
| 6 | 지출 |  |  |
| 7 | 비고 |  |  |
|  | No |  |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 입출금일자 |  |  |
| 2 | 계좌번호 |  |  |
| 3 | 은행명 |  |  |
| 4 | 예금종류 |  |  |
| 5 | 전일잔고 |  |  |
| 6 | 수입 |  |  |
| 7 | 지출 |  |  |
| 8 | 금일잔고 |  |  |
|  | No |  |  |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 입력일자 |  |  |
| 2 | 내용 |  |  |
| 3 | 거래처명 |  |  |
| 4 | 수입 |  |  |
| 5 | 지출 |  |  |
| 6 | 비고 |  |  |
|  | No |  |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **자금일보 엑셀자료 업로드** → `btn_ExcelUP_onclick`
- `btn_04`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `dsGbn==true` → 수정중 탭 이동 불가
