# Pay\FPInComeCalcPgm.xfdl

## API Calls (12)

**1. line 121** — callback: `fn_afterSearch`
- args: `"CD_DEPT="+sDeptCd+" 업적년월="+sYYMM`
- outDatasets: ds_person=ds_output

**2. line 164** — callback: `fn_afterSave`
- args: `"NO_REGIST="+gv_userId`
- inDatasets: ds_input=ds_pay:U

**3. line 202** — callback: `fn_afterDelete`
- args: `"업적년월="+sYYMM+" 점포코드="+sDeptCd+" 사원코드="+sNO_EMP+" 등록사원코드="+gv_userId`

**4. line 300** — callback: `fn_afterMomCopy`
- inDatasets: ds_input=ds_input2
- outDatasets: ds_premon=ds_output

**5. line 331** — callback: `fn_afterableCalc`
- inDatasets: ds_input=ds_input
- outDatasets: ds_calc=ds_output

**6. line 518** — callback: `fn_afterTranscheck`
- inDatasets: ds_input=ds_input
- outDatasets: ds_close=ds_output

**7. line 631** — callback: `fn_afterClose`
- inDatasets: ds_input=ds_input4

**8. line 1259** — callback: `fn_afterSearch2`
- args: `"ACCYYMM="+sYYMM+" NO_EMP="+sNO_EMP`
- outDatasets: ds_total=ds_output1", ds_pay=ds_output2", ds_tab00=ds_output3", ds_tab01=ds_output4", ds_tab02=ds_output5", ds_tab03=ds_output6

**9. line 1345** — callback: `fn_afterFPaccountBatchAll`
- args: `"업적년월="+strACCYYMM+" DT_SCHEDULE="+vDay+" 작업자="+gv_userId`

**10. line 1419** — callback: `fn_afterBatchJisa`
- args: `"등록사원코드="+gv_userId`
- inDatasets: ds_input=ds_person_fsp

**11. line 1485** — callback: `fn_afterBatch`
- args: `"등록사원코드="+gv_userId`
- inDatasets: ds_input=ds_person_fsp

**12. line 1536** — callback: `fn_aftercloseCheck`
- inDatasets: ds_input=ds_input
- outDatasets: ds_close=ds_output

## DTOs (Datasets)

### `ds_calc` (2 cols)

| Column | Type | Size |
|---|---|---|
| ABL_CALC | STRING | 1 |
| YN_CLOSEBTN | STRING | 1 |

### `ds_close` (1 cols)

| Column | Type | Size |
|---|---|---|
| ABL_CLOSE | STRING | 1 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

### `ds_input2` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 사원코드 | STRING | 256 |

### `ds_input3` (4 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 256 |
| CD_BRANCH | STRING | 256 |
| NO_EMP | STRING | 256 |
| NO_REGIST | STRING | 256 |

### `ds_input4` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 마감여부 | STRING | 256 |
| 작업자 | STRING | 256 |

### `ds_pay` (21 cols)

| Column | Type | Size |
|---|---|---|
| SEQNO | STRING | 20 |
| ACCYYMM | STRING | 6 |
| CD_BRANCH | STRING | 10 |
| NO_EMP | STRING | 10 |
| ACCITEMCODE | STRING | 10 |
| ACCITEMNAME | STRING | 30 |
| NM_KORNAME | STRING | 30 |
| REC_COUNT | INT | 6 |
| CVT_AMOUNT | BIGDECIMAL | 20 |
| K_PREMIUM | BIGDECIMAL | 20 |
| CAL_AMOUNT | BIGDECIMAL | 20 |
| ADD_AMOUNT | BIGDECIMAL | 20 |
| PAY_AMOUNT | BIGDECIMAL | 20 |
| TAX_YN | STRING | 1 |
| DDT_YN | STRING | 1 |
| CONTRACT_LIST | STRING | 1073741823 |
| USE_YN | STRING | 1 |
| EDIT_YN1 | STRING | 1 |
| EDIT_YN2 | STRING | 1 |
| EDIT_YN3 | STRING | 1 |
| PAY_RATE | BIGDECIMAL | 12 |

### `ds_person` (9 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 데이터변경상태 | STRING | 2 |
| 마감여부 | STRING | 2 |
| 팀명 | STRING | 256 |
| 근무상태 | STRING | 256 |

### `ds_person_fsp` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 점포코드 | STRING | 10 |
| 사원코드 | STRING | 50 |

### `ds_premon` (19 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 256 |
| CD_BRANCH | STRING | 256 |
| NO_EMP | STRING | 256 |
| ACCITEMCODE | STRING | 256 |
| ACCITEMNAME | STRING | 256 |
| NM_KORNAME | STRING | 256 |
| REC_COUNT | STRING | 256 |
| CVT_AMOUNT | STRING | 256 |
| K_PREMIUM | STRING | 256 |
| CAL_AMOUNT | STRING | 256 |
| ADD_AMOUNT | STRING | 256 |
| PAY_AMOUNT | STRING | 256 |
| TAX_YN | STRING | 256 |
| DDT_YN | STRING | 256 |
| CONTRACT_LIST | STRING | 256 |
| USE_YN | STRING | 256 |
| EDIT_YN1 | STRING | 256 |
| EDIT_YN2 | STRING | 256 |
| EDIT_YN3 | STRING | 256 |

### `ds_tab00` (32 cols)

| Column | Type | Size |
|---|---|---|
| CD_PAYTYPE | STRING | 10 |
| CONTRACT_ST | STRING | 10 |
| ACCITEMNAME | STRING | 256 |
| ACCYYMM | STRING | 6 |
| CD_BRANCH | STRING | 10 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 256 |
| CONTACTNO | STRING | 20 |
| PAIDTIMES | INT | 6 |
| 계약자명 | STRING | 50 |
| MON_PREMIUM | BIGDECIMAL | 20 |
| ADT_PREMIUM | BIGDECIMAL | 20 |
| K_PREMIUM | BIGDECIMAL | 20 |
| PAY_RATE | BIGDECIMAL | 12 |
| DELAY_RATE | BIGDECIMAL | 12 |
| PAY_CHARGE | BIGDECIMAL | 20 |
| ACCITEMCODE | STRING | 10 |
| SEQNO | STRING | 20 |
| LONGSHORT_GB | STRING | 10 |
| CONTRACT_GB | STRING | 10 |
| DT_CONTRACT | STRING | 8 |
| NEXT_TIMES | INT | 6 |
| PAY_METHOD | STRING | 10 |
| INSUR_AND_CAR | STRING | 100 |
| BOJONG_CODE | STRING | 10 |
| ISR_CHARGE | BIGDECIMAL | 20 |
| DT_REORG | STRING | 6 |
| K_RATE | BIGDECIMAL | 12 |
| A_RATE | BIGDECIMAL | 12 |
| YN_TARGET | STRING | 1 |

### `ds_tab01` (32 cols)

| Column | Type | Size |
|---|---|---|
| CD_PAYTYPE | STRING | 10 |
| CONTRACT_ST | STRING | 10 |
| ACCITEMNAME | STRING | 256 |
| ACCYYMM | STRING | 6 |
| CD_BRANCH | STRING | 10 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 256 |
| CONTACTNO | STRING | 20 |
| PAIDTIMES | INT | 6 |
| 계약자명 | STRING | 50 |
| MON_PREMIUM | BIGDECIMAL | 20 |
| ADT_PREMIUM | BIGDECIMAL | 20 |
| K_PREMIUM | BIGDECIMAL | 20 |
| PAY_RATE | BIGDECIMAL | 12 |
| DELAY_RATE | BIGDECIMAL | 12 |
| PAY_CHARGE | BIGDECIMAL | 20 |
| ACCITEMCODE | STRING | 10 |
| SEQNO | STRING | 20 |
| LONGSHORT_GB | STRING | 10 |
| CONTRACT_GB | STRING | 10 |
| DT_CONTRACT | STRING | 8 |
| NEXT_TIMES | INT | 6 |
| PAY_METHOD | STRING | 10 |
| INSUR_AND_CAR | STRING | 100 |
| BOJONG_CODE | STRING | 10 |
| ISR_CHARGE | BIGDECIMAL | 20 |
| DT_REORG | STRING | 6 |
| K_RATE | BIGDECIMAL | 12 |
| A_RATE | BIGDECIMAL | 12 |
| YN_TARGET | STRING | 1 |

### `ds_tab02` (32 cols)

| Column | Type | Size |
|---|---|---|
| CONTRACT_ST | STRING | 10 |
| ACCITEMNAME | STRING | 256 |
| ACCYYMM | STRING | 6 |
| CD_BRANCH | STRING | 10 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 256 |
| CONTACTNO | STRING | 20 |
| PAIDTIMES | INT | 6 |
| 계약자명 | STRING | 50 |
| MON_PREMIUM | BIGDECIMAL | 20 |
| ADT_PREMIUM | BIGDECIMAL | 20 |
| ISR_CHARGE | BIGDECIMAL | 20 |
| PAY_RATE | BIGDECIMAL | 12 |
| DELAY_RATE | BIGDECIMAL | 12 |
| PAY_CHARGE | BIGDECIMAL | 20 |
| CD_PAYTYPE | STRING | 10 |
| K_PREMIUM | BIGDECIMAL | 20 |
| ACCITEMCODE | STRING | 10 |
| SEQNO | STRING | 20 |
| LONGSHORT_GB | STRING | 10 |
| CONTRACT_GB | STRING | 10 |
| DT_CONTRACT | STRING | 8 |
| NEXT_TIMES | INT | 6 |
| PAY_METHOD | STRING | 10 |
| INSUR_AND_CAR | STRING | 100 |
| BOJONG_CODE | STRING | 10 |
| DT_REORG | STRING | 6 |
| K_RATE | BIGDECIMAL | 12 |
| A_RATE | BIGDECIMAL | 12 |
| YN_TARGET | STRING | 1 |

### `ds_tab03` (32 cols)

| Column | Type | Size |
|---|---|---|
| CONTRACT_GB | STRING | 10 |
| ACCITEMNAME | STRING | 256 |
| ACCYYMM | STRING | 6 |
| CD_BRANCH | STRING | 10 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| ISRCORPCD | STRING | 10 |
| ISRCORPNM | STRING | 256 |
| CONTACTNO | STRING | 20 |
| PAIDTIMES | INT | 6 |
| 계약자명 | STRING | 50 |
| CAR_NUMBER | STRING | 100 |
| MON_PREMIUM | BIGDECIMAL | 20 |
| MULGUN_GRADE | STRING | 10 |
| JABO_RECRUIT | BIGDECIMAL | 20 |
| JABO_OVERRIDE | BIGDECIMAL | 20 |
| PAY_RATE | BIGDECIMAL | 12 |
| ISR_CHARGE | BIGDECIMAL | 20 |
| PAY_CHARGE | BIGDECIMAL | 20 |
| CD_PAYTYPE | STRING | 10 |
| CONTRACT_ST | STRING | 10 |
| DELAY_RATE | BIGDECIMAL | 12 |
| ACCITEMCODE | STRING | 10 |
| SEQNO | STRING | 20 |
| LONGSHORT_GB | STRING | 10 |
| DT_CONTRACT | STRING | 8 |
| NEXT_TIMES | INT | 6 |
| BOJONG_CODE | STRING | 10 |
| DT_REORG | STRING | 6 |
| K_RATE | BIGDECIMAL | 12 |
| A_RATE | BIGDECIMAL | 12 |
| YN_TARGET | STRING | 1 |

### `ds_total` (11 cols)

| Column | Type | Size |
|---|---|---|
| 점포명 | STRING | 256 |
| NO_EMP | STRING | 256 |
| NM_KORNAME | STRING | 256 |
| PAY_TOTAL | STRING | 256 |
| ADD_TOTAL | STRING | 256 |
| ASSESSMENT | STRING | 256 |
| TAX_AMOUNT | STRING | 256 |
| FREE_TOTAL | STRING | 256 |
| FORWARD_AMOUNT | STRING | 256 |
| REALPAY_AMOUNT | STRING | 256 |
| BIGODESC | STRING | 256 |

### `ds_trans` (1 cols)

| Column | Type | Size |
|---|---|---|
| ABL_CLOSE | STRING | 1 |

## UI Components

### Labels (27)
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority00`: 업적년월
- `stc_03`: 15
- `stc_01`: 20
- `stc_12`: 10
- `stc_02`: 10
- `stc_04`: 10
- `stc_05`: 10
- `sta_gridListCnt01`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 정산대상
- `st_STitle01`: 정산총액
- `stc_authBtn00`: 가감수수료(세후)
- `stc_authBtn01`: 전월부치
- `stc_authBtn02`: 실지급액
- `stc_cdProgram`: 산출수수료
- `stc_boardId`: 가감수수료(세전)
- `stc_noDisplay`: 정산수수료(과세표준)
- `stc_authBtn08`: 원천세(3.3%)
- `st_STitle00`: 수수료 내역
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (7)
- **MaskEdit** (7): MaskEdit00, MaskEdit01, MaskEdit02, MaskEdit03, MaskEdit04, MaskEdit05, MaskEdit06

### UI ↔ Dataset Bindings (7)
- `div_detail00.MaskEdit00.value` ↔ `ds_total.PAY_TOTAL`
- `div_detail00.MaskEdit01.value` ↔ `ds_total.ADD_TOTAL`
- `div_detail00.MaskEdit02.value` ↔ `ds_total.ASSESSMENT`
- `div_detail00.MaskEdit03.value` ↔ `ds_total.TAX_AMOUNT`
- `div_detail00.MaskEdit04.value` ↔ `ds_total.FREE_TOTAL`
- `div_detail00.MaskEdit05.value` ↔ `ds_total.FORWARD_AMOUNT`
- `div_detail00.MaskEdit06.value` ↔ `ds_total.REALPAY_AMOUNT`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급타입 | 데이터변경상태 |  |
| 1 | 지급타입 | 데이터변경상태 |  |
| 1 | 구분 | 데이터변경상태 |  |
| 1 | 구분 | 데이터변경상태 |  |
| 1 |  | 데이터변경상태 |  |
| 2 | 구분 | 사원코드 |  |
| 2 | 구분 | 사원코드 |  |
| 2 | 수수료항목 | 사원코드 |  |
| 2 | 수수료항목 | 사원코드 |  |
| 2 | FP | 사원코드 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 수수료항목 | 사원명 |  |
| 3 | 수수료항목 | 사원명 |  |
| 3 | 보험사 | 사원명 |  |
| 3 | 보험사 | 사원명 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 보험사 | 점포명 |  |
| 4 | 보험사 | 점포명 |  |
| 4 | 증권번호 | 점포명 |  |
| 4 | 증권번호 | 점포명 |  |
| 4 | 지점 | 점포명 |  |
| 5 | 증권번호 | 팀명 |  |
| 5 | 증권번호 | 팀명 |  |
| 5 | 회차 | 팀명 |  |
| 5 | 회차 | 팀명 |  |
| 5 | 팀명 | 팀명 |  |
| 6 | 회차 | 근무상태 |  |
| 6 | 회차 | 근무상태 |  |
| 6 | 계약자명 | 근무상태 |  |
| 6 | 차량번호
 차대번호 | 근무상태 |  |
| 6 | 근무
 상태 | 근무상태 |  |
| 7 | 계약자명 | 계약자명 |  |
| 7 | 계약자명 | 계약자명 |  |
| 7 | 보험료 | 계약자명 |  |
| 7 | 계약자명 | 계약자명 |  |
| 8 | 보험료 | MON_PREMIUM |  |
| 8 | 보험료 | MON_PREMIUM |  |
| 8 | 환산수정P | MON_PREMIUM |  |
| 8 | 보험료 | MON_PREMIUM |  |
| 9 | 환산수정P | MULGUN_GRADE |  |
| 9 | 환수수정P | MULGUN_GRADE |  |
| 9 | 원수사 지급액 | MULGUN_GRADE |  |
| 9 | 물건
 등급 | MULGUN_GRADE |  |
| 10 | K성적 | PAY_RATE | 0.00 |
| 10 | K성적 | PAY_RATE | 0.00 |
| 10 | 지급율(%) | PAY_RATE | 0.00 |
| 10 | 지급율(%) | PAY_RATE | 0.00 |
| 11 | 지급율(%) | PAY_CHARGE |  |
| 11 | 지급율(%) | PAY_CHARGE |  |
| 11 | 연체율(%) | PAY_CHARGE |  |
| 11 | FP수수료 | PAY_CHARGE |  |
| 12 | 연체율(%) | PAY_CHARGE |  |
| 12 | 연체율(%) | PAY_CHARGE |  |
| 12 | 지급수수료 | PAY_CHARGE |  |
| 13 | 지급수수료 | PAY_CHARGE |  |
| 13 | 지급수수료 | PAY_CHARGE |  |
|  | NO |  |  |
|  | NO |  |  |
|  | NO |  |  |
|  | NO |  |  |
|  | NO |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | CVT_AMOUNT |  |
| 2 | K성적 | K_PREMIUM |  |
| 3 |  | CAL_AMOUNT |  |
| 4 |  | ADD_AMOUNT |  |
| 5 |  | PAY_AMOUNT |  |
| 6 | 과세 | TAX_YN |  |
| 7 | 공제 | DDT_YN |  |
|  | 수수료항목 | ACCITEMNAME |  |
|  | 환산 | ACCITEMNAME |  |
|  | 수정P | ACCITEMNAME |  |
|  | 산출 | ACCITEMNAME |  |
|  | 수수료 | ACCITEMNAME |  |
|  | 수수료 | ACCITEMNAME |  |
|  | 가감 | ACCITEMNAME |  |
|  | 정산 | ACCITEMNAME |  |
|  | 수수료 | ACCITEMNAME |  |

### Buttons (13)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_05`: **FP단위정산** → `fn_FPaccount`
- `btn_06`: **정산마감** → `fn_btnClose`
- `btn_04`: **추가정산** → `fn_jisaFPaccount`
- `btn_07`: **전체배치** → `fn_FPaccountBatchAll`
- `btn_03`: **전월복사** → `btn_03_onclick`
- `Button00`: **엑셀2** → `Div01_Button00_onclick`
- `Button00`: **엑셀2** → `Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[required]** `Base.isEmpty(sNo_emp)` → 정산대상을 선택하세요
- **[business]** `fv_sAuth == "00008" \|\| // fv_sAuth == "00030" ) if ( gv_orgAuthCode == '00'` → 사용자 정의 수수료만 삭제 가능합니다.
