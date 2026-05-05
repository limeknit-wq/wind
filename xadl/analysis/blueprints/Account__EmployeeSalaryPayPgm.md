# Account\EmployeeSalaryPayPgm.xfdl

## API Calls (8)

**1. line 114** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input

**2. line 179** — callback: `fn_afterSave`
- args: `"OVER_WRITE="+sUPgbn`

**3. line 459** — callback: `fn_afterSearch2`
- args: `"NO_EMP="+sNo_Emp`
- outDatasets: ds_sawon=ds_output

**4. line 486** — callback: `fn_Batch`
- args: `"PAY_YYMM="+fv_Date`
- outDatasets: ds_close=ds_output

**5. line 538** — callback: `fn_afterSave`
- args: `"gbn="+TrId+" PAY_YYMM="+fv_Date`

**6. line 638** — callback: ``
- args: `"PAY_YYMM="+fv_Date`

**7. line 673** — callback: `fn_afterSearch3`
- inDatasets: ds_input=ds_input
- outDatasets: ds_transfer=ds_output

**8. line 715** — callback: `fn_afterReport`
- args: `"업적년월="+sYYMM+" 사원코드="+sNO_EMP`
- outDatasets: ds_report=ds_out_report

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 2 |
| 코드명 | STRING | 10 |

### `ds_close` (2 cols)

| Column | Type | Size |
|---|---|---|
| PAY_YYMM | STRING | 6 |
| CLOSE_YN | STRING | 1 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| TABINDEX | STRING | 2 |
| CD_DEPT | STRING | 20 |
| PAY_YYMM | STRING | 12 |
| YN_SEND | STRING | 2 |
| YN_CONFIRM | STRING | 20 |

### `ds_sawon` (39 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 퇴직일자 | STRING | 256 |
| 직책코드 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 은행명 | STRING | 256 |
| 계좌번호 | STRING | 256 |
| 예금주 | STRING | 256 |
| BASE_SALARY | STRING | 256 |
| NOTAX_FOOD | STRING | 256 |
| NOTAX_CAR | STRING | 256 |
| BONUS_AMT | STRING | 256 |
| PREPAY_AMT | STRING | 256 |
| ETC_AMT | STRING | 256 |
| PS_FOURINS1 | STRING | 256 |
| PS_FOURINS2 | STRING | 256 |
| PS_FOURINS3 | STRING | 256 |
| PS_FOURINS4 | STRING | 256 |
| TAX_INCOME | STRING | 256 |
| TAX_AREA | STRING | 256 |
| TAX_RURAL | STRING | 256 |
| RTNTAX_INCOME | STRING | 256 |
| RTNTAX_AREA | STRING | 256 |
| ETC_DEDUCT | STRING | 256 |
| CP_FOURINS1 | STRING | 256 |
| CP_FOURINS2 | STRING | 256 |
| CP_FOURINS3 | STRING | 256 |
| CP_FOURINS4 | STRING | 256 |
| CP_FOURINS5 | STRING | 256 |
| RETIRE_FUND | STRING | 256 |
| ADD_DEDUCT | STRING | 256 |
| PAY_TOTAL | STRING | 256 |
| PERS_TOTAL | STRING | 256 |
| CORP_TOTAL | STRING | 256 |
| DEDUCT_TOTAL | STRING | 256 |
| SALARY_AMOUNT | STRING | 256 |

### `ds_se_sample` (4 cols)

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 256 |
| 사원번호 | STRING | 256 |
| 사원명 | STRING | 256 |
| 비고 | STRING | 256 |

### `ds_tab00` (49 cols)

| Column | Type | Size |
|---|---|---|
| PAY_YYMM | STRING | 6 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| ETC_REMARK | STRING | 100 |
| CD_BRANCH | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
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
| 순서2 | INT | 11 |
| 주민번호 | STRING | 256 |

### `ds_tab01` (45 cols)

| Column | Type | Size |
|---|---|---|
| PAY_YYMM | STRING | 6 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| ETC_REMARK | STRING | 100 |
| CD_BRANCH | STRING | 10 |
| 점포명 | STRING | 256 |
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

### `ds_transfer` (7 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| BANK_NAME | STRING | 20 |
| ACCOUNTNUM | STRING | 20 |
| REALPAIDAMT | BIGDECIMAL | 20 |
| MY_ACC | STRING | 30 |
| U_ACC | STRING | 30 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (26)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 지급여부
- `stc_01`: 15
- `stc_03`: 15
- `sta_cdAuthority00`: 지급년월
- `stc_02`: 15
- `sta_cdAuthority01`: 지사확인
- `stc_04`: 15
- `stc_05`: 15
- `stc_06`: 15
- `sta_cdAuthority02`: 수정하기
- `stc_07`: 15
- `stc_23`: 5
- `st_STitle`: 내근직 급여
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `sta_cdAuthority`: 지점계
- `stc_01`: 15
- `stc_02`: 15
- `stc_01`: 5
- `stc_40`: 15

### Input Controls (4)
- **Combo** (2): cbo_status, cbo_confirm
- **Radio** (1): rdo_subsum
- **CheckBox** (1): chk_update

### Combo/Radio Options
- **cbo_status** (Combo): - 전체 - | T=지급 | F=미지급
- **rdo_subsum** (Radio): T=보기 | F=숨김

### Grid Columns

**`grd_list00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 지급년월 | 지급년월 |  |
| 1 | 사원번호 | 사원번호 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 비고 | 비고 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | 점포명 |  |
| 1 | 본부 | 점포명 |  |
| 1 | 지점명 | 점포명 |  |
| 2 | 지사 | PAY_YYMM | @@@@-@@ |
| 2 |  | PAY_YYMM | @@@@-@@ |
| 3 | 지점 | BASE_SALARY |  |
| 3 |  | BASE_SALARY |  |
| 4 | 사원번호 | NOTAX_FOOD |  |
| 4 |  | NOTAX_FOOD |  |
| 5 | 주민번호 | NOTAX_CAR |  |
| 5 |  | NOTAX_CAR |  |
| 6 | 사원명 | BONUS_AMT |  |
| 6 | 상여금 | BONUS_AMT |  |
| 7 | 직책 | PREPAY_AMT |  |
| 7 | 선지급수당 | PREPAY_AMT |  |
| 8 |  | ETC_AMT |  |
| 8 | 기타수당 | ETC_AMT |  |
| 9 |  | PS_FOURINS1 |  |
| 9 | 본인부담 | PS_FOURINS1 |  |
| 9 | 국민연금 | PS_FOURINS1 |  |
| 10 |  | PS_FOURINS2 |  |
| 10 | 건강보험 | PS_FOURINS2 |  |
| 11 | 입사일자 | PS_FOURINS3 |  |
| 11 | 요양보험 | PS_FOURINS3 |  |
| 12 | 퇴사일자 | PS_FOURINS4 |  |
| 12 | 고용보험 | PS_FOURINS4 |  |
| 13 | 은행명 | TAX_INCOME |  |
| 13 | 근로소득세 | TAX_INCOME |  |
| 14 | 예금주 | TAX_AREA |  |
| 14 | 지방소득세 | TAX_AREA |  |
| 15 | 계좌번호 | TAX_RURAL |  |
| 15 | 농특세 | TAX_RURAL |  |
| 16 |  | RTNTAX_INCOME |  |
| 16 | 연말정산 | RTNTAX_INCOME |  |
| 16 | 환급소득세 | RTNTAX_INCOME |  |
| 17 |  | RTNTAX_AREA |  |
| 17 | 환급주민세 | RTNTAX_AREA |  |
| 18 |  | ETC_DEDUCT |  |
| 18 | 기타공제 | ETC_DEDUCT |  |
| 19 | 상여금 | CP_FOURINS1 |  |
| 19 | 회사부담 | CP_FOURINS1 |  |
| 19 | 국민연금 | CP_FOURINS1 |  |
| 20 | 선지급수당 | CP_FOURINS2 |  |
| 20 | 건강보험 | CP_FOURINS2 |  |
| 21 | 기타수당 | CP_FOURINS3 |  |
| 21 | 요양보험 | CP_FOURINS3 |  |
| 22 | 본인부담 | CP_FOURINS4 |  |
| 22 | 국민연금 | CP_FOURINS4 |  |
| 22 | 고용보험 | CP_FOURINS4 |  |
| 23 | 건강보험 | CP_FOURINS5 |  |
| 23 | 산재보험 | CP_FOURINS5 |  |
| 24 | 요양보험 | RETIRE_FUND |  |
| 24 | 퇴직부담금 | RETIRE_FUND |  |
| 25 | 고용보험 | ADD_DEDUCT |  |
| 25 | 추가공제 | ADD_DEDUCT |  |
| 26 | 근로소득세 | PAY_TOTAL |  |
| 26 | 지급총액 | PAY_TOTAL |  |
| 27 | 지방소득세 | PERS_TOTAL |  |
| 27 | 본인부담합계 | PERS_TOTAL |  |
| 28 | 농특세 | CORP_TOTAL |  |
| 28 | 회사부담합계 | CORP_TOTAL |  |
| 29 | 연말정산 | DEDUCT_TOTAL |  |
| 29 | 환급소득세 | DEDUCT_TOTAL |  |
| 29 | 공제총액 | DEDUCT_TOTAL |  |
| 30 | 환급주민세 | BR_DEDUCT_TOTAL |  |
| 30 | 지사공제총액 | BR_DEDUCT_TOTAL |  |
| 31 | 기타공제 | SALARY_AMOUNT |  |
| 31 | 차감지급액 | SALARY_AMOUNT |  |
| 32 | 회사부담 | CP_FOURINS1 |  |
| 32 | 국민연금 | CP_FOURINS1 |  |
| 33 | 건강보험 | CP_FOURINS2 |  |
| 34 | 요양보험 | CP_FOURINS3 |  |
| 35 | 고용보험 | CP_FOURINS4 |  |
| 36 | 산재보험 | CP_FOURINS5 |  |
| 37 | 퇴직부담금 | RETIRE_FUND |  |
| 38 | 추가공제 | ADD_DEDUCT |  |
| 39 | 지급총액 | PAY_TOTAL |  |
| 40 | 본인부담합계 | PERS_TOTAL |  |
| 41 | 회사부담합계 | CORP_TOTAL |  |
| 42 | 공제총액 | DEDUCT_TOTAL |  |
| 43 | 지사공제총액 | BR_DEDUCT_TOTAL |  |
| 44 | 차감지급액 | SALARY_AMOUNT |  |
| 45 | 비고 | ETC_REMARK |  |
|  | NO | (expr) |  |
|  | 지사 | (expr) |  |
|  | 확인 | (expr) |  |
|  | 지급 | (expr) |  |
|  | 여부 | (expr) |  |
|  | 급여 | (expr) |  |
|  | 지급월 | (expr) |  |
|  | 기본급 | (expr) |  |
|  | (월급여) | (expr) |  |
|  | 식대비 | (expr) |  |
|  | (비과세) | (expr) |  |
|  | 자가운전비 | (expr) |  |
|  | (비과세) | (expr) |  |
|  | NO | (expr) |  |
|  | 급여 | (expr) |  |
|  | 지급월 | (expr) |  |
|  | 기본급 | (expr) |  |
|  | (월급여) | (expr) |  |
|  | 식대비 | (expr) |  |
|  | (비과세) | (expr) |  |
|  | 자가운전비 | (expr) |  |
|  | (비과세) | (expr) |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 은행명 | BANK_NAME |  |
| 2 | 계좌번호 | ACCOUNTNUM |  |
| 3 | 송금액 | REALPAIDAMT |  |
| 4 | 송금계좌표시 | MY_ACC |  |
| 5 | 입금계좌표시 | U_ACC |  |
|  | NO | (expr) |  |

### Buttons (19)
- `btn_02`: **일괄 지급** → `btn_Pay`
- `btn_03`: **일괄 미지급** → `btn_Pay`
- `btn_04`: **추가생성** → `fn_Btn_Batch`
- `btn_05`: **전월복사** → `fn_Btn_Batch`
- `btn_07`: **송금파일** → `Div01_btn_07_onclick`
- `btn_08`: **명세서출력** → `Div01_btn_08_onclick`
- `btn_09`: **월마감** → `Div01_btn_09_onclick`
- `btn_06`: **일괄생성** → `fn_Btn_Batch`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_01`: **행삭제** → `btn_02_onclick`
- `btn_11`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_10`: **엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_12`: **전체삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
