# Account\EmployeeSalaryPayExceptionPgm.xfdl

## API Calls (2)

**1. line 78** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output1", ds_excep=ds_output2

**2. line 130** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_excep:U

## DTOs (Datasets)

### `ds_excep` (46 cols)

| Column | Type | Size |
|---|---|---|
| PAY_YYMM | STRING | 6 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| ETC_REMARK | STRING | 100 |
| CD_BRANCH | STRING | 10 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| CD_JOBRES | STRING | 10 |
| DT_COENT | STRING | 8 |
| DT_RETIRE | STRING | 8 |
| NO_RES | STRING | 13 |
| BANK_NAME | STRING | 20 |
| ACCOUNTNUM | STRING | 20 |
| DEPOSITOR | STRING | 30 |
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
| BR_DEDUCT_TOTAL | BIGDECIMAL | 20 |
| SALARY_AMOUNT | BIGDECIMAL | 20 |
| YN_SEND | STRING | 1 |
| YN_TARGET | STRING | 1 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 20 |
| SPAY_YYMM | STRING | 12 |
| YN_SEND | STRING | 2 |

### `ds_list` (49 cols)

| Column | Type | Size |
|---|---|---|
| 순서2 | STRING | 256 |
| PAY_YYMM | STRING | 6 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| ETC_REMARK | STRING | 100 |
| CD_BRANCH | STRING | 10 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| CD_JOBRES | STRING | 10 |
| DT_COENT | STRING | 8 |
| DT_RETIRE | STRING | 8 |
| NO_RES | STRING | 13 |
| BANK_NAME | STRING | 20 |
| ACCOUNTNUM | STRING | 20 |
| DEPOSITOR | STRING | 30 |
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
| BR_DEDUCT_TOTAL | BIGDECIMAL | 20 |
| SALARY_AMOUNT | BIGDECIMAL | 20 |
| YN_CONFIRM | STRING | 10 |
| YN_SEND | STRING | 1 |
| YN_CLOSE | STRING | 1 |
| YN_TARGET | STRING | 1 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (20)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 지급여부
- `stc_01`: 15
- `stc_03`: 15
- `sta_cdAuthority00`: 업적년월
- `stc_02`: 15
- `stc_05`: 15
- `stc_04`: 15
- `sta_cdAuthority01`: 지사계
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 내근직 급여 예외 처리
- `stc_00`: 3
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `stc_01`: 15

### Input Controls (2)
- **Combo** (1): cbo_status
- **Radio** (1): rdo_subsum

### Combo/Radio Options
- **cbo_status** (Combo): - 전체 - | T=지급 | F=미지급
- **rdo_subsum** (Radio): T=보기 | F=숨김

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | No |  |  |
| 2 | 소속 | 본부명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지사명 | 지사명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 사원번호 | NO_EMP |  |
| 6 | 사원명 | NM_KORNAME |  |
| 7 | 직책 | CD_JOBRES |  |
| 8 |  | PAY_YYMM | EXPR(getRowLevel(currow)>0 ? "":"@@@@-@@") |
| 9 | 입사일자 | DT_COENT |  |
| 10 | 퇴사일자 | DT_RETIRE |  |
| 11 | 은행명 | BANK_NAME |  |
| 12 | 예금주 | DEPOSITOR |  |
| 13 | 계좌번호 | ACCOUNTNUM |  |
| 14 |  | BASE_SALARY |  |
| 15 |  | NOTAX_FOOD |  |
| 16 |  | NOTAX_CAR |  |
| 17 | 상여금 | BONUS_AMT |  |
| 18 | 선지급수당 | PREPAY_AMT |  |
| 19 | 기타수당 | ETC_AMT |  |
| 20 | 본인부담 | PS_FOURINS1 |  |
| 20 | 국민연금 | PS_FOURINS1 |  |
| 21 | 건강보험 | PS_FOURINS2 |  |
| 22 | 요양보험 | PS_FOURINS3 |  |
| 23 | 고용보험 | PS_FOURINS4 |  |
| 24 | 근로소득세 | TAX_INCOME |  |
| 25 | 지방소득세 | TAX_AREA |  |
| 26 | 농특세 | TAX_RURAL |  |
| 27 | 연말정산 | RTNTAX_INCOME |  |
| 27 | 환급소득세 | RTNTAX_INCOME |  |
| 28 | 환급주민세 | RTNTAX_AREA |  |
| 29 | 기타공제 | ETC_DEDUCT |  |
| 30 | 회사부담 | CP_FOURINS1 |  |
| 30 | 국민연금 | CP_FOURINS1 |  |
| 31 | 건강보험 | CP_FOURINS2 |  |
| 32 | 요양보험 | CP_FOURINS3 |  |
| 33 | 고용보험 | CP_FOURINS4 |  |
| 34 | 산재보험 | CP_FOURINS5 |  |
| 35 | 퇴직부담금 | RETIRE_FUND |  |
| 36 | 추가공제 | ADD_DEDUCT |  |
| 37 | 지급총액 | PAY_TOTAL |  |
| 38 | 본인부담합계 | PERS_TOTAL |  |
| 39 | 회사부담합계 | CORP_TOTAL |  |
| 40 | 공제총액 | DEDUCT_TOTAL |  |
| 41 | 지사공제총액 | BR_DEDUCT_TOTAL |  |
| 42 | 차감지급액 | SALARY_AMOUNT |  |
| 43 | 비고 | ETC_REMARK |  |
|  |  | YN_TARGET |  |
|  | 급여 | YN_TARGET |  |
|  | 지급월 | YN_TARGET |  |
|  | 기본급 | YN_TARGET |  |
|  | (월급여) | YN_TARGET |  |
|  | 식대비 | YN_TARGET |  |
|  | (비과세) | YN_TARGET |  |
|  | 자가운전비 | YN_TARGET |  |
|  | (비과세) | YN_TARGET |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | No |  |  |
| 2 | 소속 | 본부명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지사 | 지사명 |  |
| 4 | 지점명 | 지점명 |  |
| 5 | 사원번호 | NO_EMP |  |
| 6 | 사원명 | NM_KORNAME |  |
| 7 | 직책 | CD_JOBRES |  |
| 8 | 입사일자 | DT_COENT |  |
| 9 | 퇴사일자 | DT_RETIRE |  |
| 10 | 은행명 | BANK_NAME |  |
| 11 | 예금주 | DEPOSITOR |  |
| 12 | 계좌번호 | ACCOUNTNUM |  |
| 13 |  | BASE_SALARY |  |
| 14 |  | NOTAX_FOOD |  |
| 15 |  | NOTAX_CAR |  |
| 16 | 상여금 | BONUS_AMT |  |
| 17 | 선지급수당 | PREPAY_AMT |  |
| 18 | 기타수당 | ETC_AMT |  |
| 19 | 본인부담 | PS_FOURINS1 |  |
| 19 | 국민연금 | PS_FOURINS1 |  |
| 20 | 건강보험 | PS_FOURINS2 |  |
| 21 | 요양보험 | PS_FOURINS3 |  |
| 22 | 고용보험 | PS_FOURINS4 |  |
| 23 | 근로소득세 | TAX_INCOME |  |
| 24 | 지방소득세 | TAX_AREA |  |
| 25 | 농특세 | TAX_RURAL |  |
| 26 | 연말정산 | RTNTAX_INCOME |  |
| 26 | 환급소득세 | RTNTAX_INCOME |  |
| 27 | 환급주민세 | RTNTAX_AREA |  |
| 28 | 기타공제 | ETC_DEDUCT |  |
| 29 | 회사부담 | CP_FOURINS1 |  |
| 29 | 국민연금 | CP_FOURINS1 |  |
| 30 | 건강보험 | CP_FOURINS2 |  |
| 31 | 요양보험 | CP_FOURINS3 |  |
| 32 | 고용보험 | CP_FOURINS4 |  |
| 33 | 산재보험 | CP_FOURINS5 |  |
| 34 | 퇴직부담금 | RETIRE_FUND |  |
| 35 | 추가공제 | ADD_DEDUCT |  |
| 36 | 지급총액 | PAY_TOTAL |  |
| 37 | 본인부담합계 | PERS_TOTAL |  |
| 38 | 회사부담합계 | CORP_TOTAL |  |
| 39 | 공제총액 | DEDUCT_TOTAL |  |
| 40 | 지사공제총액 | BR_DEDUCT_TOTAL |  |
| 41 | 차감지급액 | SALARY_AMOUNT |  |
| 42 | 비고 | ETC_REMARK |  |
|  |  | YN_TARGET |  |
|  | 기본급 | YN_TARGET |  |
|  | (월급여) | YN_TARGET |  |
|  | 식대비 | YN_TARGET |  |
|  | (비과세) | YN_TARGET |  |
|  | 자가운전비 | YN_TARGET |  |
|  | (비과세) | YN_TARGET |  |

### Buttons (8)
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

- **[business]** `ds_list.rowcount == 0` → 추가할 데이터가 없습니다.
