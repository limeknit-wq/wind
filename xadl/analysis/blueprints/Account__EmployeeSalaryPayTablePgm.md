# Account\EmployeeSalaryPayTablePgm.xfdl

## API Calls (2)

**1. line 83** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 134** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| YN_USE | STRING | 2 |
| SAPP_YYMM | STRING | 12 |
| EAPP_YYMM | STRING | 12 |

### `ds_list` (32 cols)

| Column | Type | Size |
|---|---|---|
| APP_YYMM | STRING | 6 |
| CD_JOBRES | STRING | 10 |
| YN_USE | STRING | 1 |
| BASE_SALARY | BIGDECIMAL | 20 |
| NOTAX_FOOD | BIGDECIMAL | 20 |
| NOTAX_CAR | BIGDECIMAL | 20 |
| BONUS_AMT | BIGDECIMAL | 20 |
| PREPAY_AMT | BIGDECIMAL | 20 |
| ETC_AMT | BIGDECIMAL | 20 |
| PS_FOURINS1 | BIGDECIMAL | 20 |
| PS_FOURINS2 | BIGDECIMAL | 20 |
| PS_FOURINS3 | BIGDECIMAL | 20 |
| PS_FOURINS4 | BIGDECIMAL | 20 |
| TAX_INCOME | BIGDECIMAL | 20 |
| TAX_AREA | BIGDECIMAL | 20 |
| TAX_RURAL | BIGDECIMAL | 20 |
| RTNTAX_INCOME | BIGDECIMAL | 20 |
| RTNTAX_AREA | BIGDECIMAL | 20 |
| ETC_DEDUCT | BIGDECIMAL | 20 |
| CP_FOURINS1 | BIGDECIMAL | 20 |
| CP_FOURINS2 | BIGDECIMAL | 20 |
| CP_FOURINS3 | BIGDECIMAL | 20 |
| CP_FOURINS4 | BIGDECIMAL | 20 |
| CP_FOURINS5 | BIGDECIMAL | 20 |
| RETIRE_FUND | BIGDECIMAL | 20 |
| ADD_DEDUCT | BIGDECIMAL | 20 |
| PAY_TOTAL | BIGDECIMAL | 20 |
| PERS_TOTAL | BIGDECIMAL | 20 |
| CORP_TOTAL | BIGDECIMAL | 20 |
| DEDUCT_TOTAL | BIGDECIMAL | 20 |
| SALARY_AMOUNT | BIGDECIMAL | 20 |
| ETC_REMARK | STRING | 100 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (12)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `sta_cdAuthority`: 사용유무
- `stc_01`: 15
- `stc_03`: 15
- `sta_cdAuthority00`: 적용년월
- `stc_02`: 15
- `stc_40`: 15
- `st_STitle`: 내근직 급여 테이블
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Combo** (1): cbo_YN

### Combo/Radio Options
- **cbo_YN** (Combo): - 전체 - | T=사용 | F=미사용

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | APP_YYMM | @@@@-@@ |
| 2 | 직책 | CD_JOBRES |  |
| 3 |  | YN_USE |  |
| 4 |  | BASE_SALARY |  |
| 5 |  | NOTAX_FOOD |  |
| 6 |  | NOTAX_CAR |  |
| 7 | 상여금 | BONUS_AMT |  |
| 8 | 선지급수당 | PREPAY_AMT |  |
| 9 | 기타수당 | ETC_AMT |  |
| 10 | 본인부담 | PS_FOURINS1 |  |
| 10 | 국민연금 | PS_FOURINS1 |  |
| 11 | 건강보험 | PS_FOURINS2 |  |
| 12 | 요양보험 | PS_FOURINS3 |  |
| 13 | 고용보험 | PS_FOURINS4 |  |
| 14 | 근로소득세 | TAX_INCOME |  |
| 15 | 지방소득세 | TAX_AREA |  |
| 16 | 농특세 | TAX_RURAL |  |
| 17 | 연말정산 | RTNTAX_INCOME |  |
| 17 | 환급소득세 | RTNTAX_INCOME |  |
| 18 | 환급주민세 | RTNTAX_AREA |  |
| 19 | 기타공제 | ETC_DEDUCT |  |
| 20 | 회사부담 | CP_FOURINS1 |  |
| 20 | 국민연금 | CP_FOURINS1 |  |
| 21 | 건강보험 | CP_FOURINS2 |  |
| 22 | 요양보험 | CP_FOURINS3 |  |
| 23 | 고용보험 | CP_FOURINS4 |  |
| 24 | 산재보험 | CP_FOURINS5 |  |
| 25 | 퇴직부담금 | RETIRE_FUND |  |
| 26 | 추가공제 | ADD_DEDUCT |  |
| 27 | 지급총액 | PAY_TOTAL |  |
| 28 | 본인부담합계 | PERS_TOTAL |  |
| 29 | 회사부담합계 | CORP_TOTAL |  |
| 30 | 공제총액 | DEDUCT_TOTAL |  |
| 31 | 차감지급액 | SALARY_AMOUNT |  |
| 32 | 비고 | ETC_REMARK |  |
|  | NO | (expr) |  |
|  | 급여 | (expr) |  |
|  | 지급월 | (expr) |  |
|  | 사용 | (expr) |  |
|  | 유무 | (expr) |  |
|  | 기본급 | (expr) |  |
|  | (월급여) | (expr) |  |
|  | 식대비 | (expr) |  |
|  | (비과세) | (expr) |  |
|  | 자가운전비 | (expr) |  |
|  | (비과세) | (expr) |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_03`: **행복사** → `btn_03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
