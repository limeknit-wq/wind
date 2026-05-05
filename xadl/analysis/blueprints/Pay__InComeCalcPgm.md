# Pay\InComeCalcPgm.xfdl

## API Calls (20)

**1. line 147** — callback: `fn_afterSearch`
- args: `"CD_DEPT="+sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tree=ds_output

**2. line 171** — callback: `fn_afterSearch`
- inDatasets: ds_input1=ds_input1
- outDatasets: ds_authCheck=ds_output

**3. line 747** — callback: `fn_afterSearch`
- args: `"업적년월="+sDate+" 점포코드="+sCdDept+" 보험사코드="+sInsureCd`
- outDatasets: ds_magam=ds_output6

**4. line 777** — callback: ``
- args: `"업적년월="+sDate+" 점포코드="+sCdDept+" 보험사코드="+sInsureCd`
- outDatasets: ds_total=ds_output0", ds_result=ds_output1", ds_income=ds_output2", ds_deduct=ds_output4

**5. line 824** — callback: `fn_upload_check_result`
- inDatasets: ds_input=ds_upload_input:A
- outDatasets: ds_upload_result=ds_output

**6. line 852** — callback: `fn_REDIST_check_result`
- inDatasets: ds_input=ds_upload_input:A
- outDatasets: ds_REDIST_result=ds_output

**7. line 981** — callback: `fn_CallBackIncomeBatch`
- args: `"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+WORKGBN+" 작업내용="+WORKNAME+" 작업항목구분코드="+WORKINITEMGBCD+" 작업항목코드="+WORKINITEMCD+" 작업자="+fv_sNoEmp`

**8. line 1011** — callback: `fn_CallBackIncomeREDIST`
- args: `"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+WORKGBN+" 작업내용="+WORKNAME+" 작업항목구분코드="+WORKINITEMGBCD+" 작업항목코드="+WORKINITEMCD+" 작업자="+fv_sNoEmp`

**9. line 1039** — callback: `fn_CallBackIncomeIndiv`
- args: `"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+WORKGBN+" 작업내용="+WORKNAME+" 작업항목구분코드="+WORKINITEMGBCD+" 작업항목코드="+WORKINITEMCD+" 작업자="+fv_sNoEmp`

**10. line 1067** — callback: `fn_CallBackIncomeSpecial`
- args: `"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+WORKGBN+" 작업내용="+WORKNAME+" 작업항목구분코드="+WORKINITEMGBCD+" 작업항목코드="+WORKINITEMCD+" 작업자="+fv_sNoEmp`

**11. line 1095** — callback: `fn_CallBackIncomeSpecial1`
- args: `"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+WORKGBN+" 작업내용="+WORKNAME+" 작업항목구분코드="+WORKINITEMGBCD+" 작업항목코드="+WORKINITEMCD+" 작업자="+fv_sNoEmp`

**12. line 1122** — callback: `fn_CallBackIncomeMagamBatch`
- args: `"업적년월="+sDate+" 점포코드="+sCdDept+" 보험사코드="+sInsureCd+" 작업구분="+WORKGBN+" 작업자="+fv_sNoEmp`

**13. line 1154** — callback: `fn_CallBackIncomeEtc`
- args: `"업적년월="+sDate+" 보험사코드="+sInsureCd+" 작업구분="+WORKGBN+" 작업자="+fv_sNoEmp`

**14. line 1383** — callback: `fn_CallBackIncomeSave`
- inDatasets: ds_input=ds_result:U

**15. line 1417** — callback: `fn_CallBackIncomeSave`
- inDatasets: ds_input=ds_income:U

**16. line 1452** — callback: `fn_CallBackIncomeSave`
- inDatasets: ds_input=ds_deduct:U

**17. line 1481** — callback: `fn_CallBackIncomeSave`
- args: `"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+sWorkGubun+" 작업내용="+sWorkContent+" 작업자="+fv_sNoEmp`

**18. line 1505** — callback: `fn_afterSearch_BRAcc`
- args: `"gbn=detail ISRCORPCD="+sInsureCd+" INITEMGBCD="+INITEMGBCD`
- outDatasets: ds_detail=ds_output

**19. line 1910** — callback: `fn_afterFPBatchProc`
- args: `"업적년월="+sDate+" 보험사코드="+sInsureCd+" 작업자="+fv_sNoEmp`

**20. line 2083** — callback: `fnAfterSearch`
- inDatasets: ds_input=ds_input3
- outDatasets: dsTreeNm+"=ds_output"

## DTOs (Datasets)

### `ds_authCheck` (1 cols)

| Column | Type | Size |
|---|---|---|
| 수수료담당자여부 | STRING | 256 |

### `ds_deduct` (10 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 6 |
| 업적년월 | STRING | 10 |
| 점포코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 항목구분코드 | STRING | 10 |
| 항목코드 | STRING | 10 |
| 항목명 | STRING | 20 |
| 금액 | BIGDECIMAL | 20 |
| 체크 | STRING | 20 |
| YN_CALC_BTN | STRING | 1 |

### `ds_detail` (11 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 10 |
| INITEMGBCD | STRING | 10 |
| INITEMCD | STRING | 10 |
| INITEMNM | STRING | 50 |
| SORTNUM | INT | 6 |
| USEYN | STRING | 1 |
| BIGO | STRING | 100 |
| CSDBFAF | STRING | 2 |
| YN_FPTARGET | STRING | 1 |
| YN_INCOMESUM | STRING | 1 |
| YN_RETURNSUM | STRING | 1 |

### `ds_income` (10 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 6 |
| 업적년월 | STRING | 10 |
| 점포코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 항목구분코드 | STRING | 10 |
| 항목코드 | STRING | 10 |
| 항목명 | STRING | 20 |
| 금액 | BIGDECIMAL | 20 |
| 체크 | BIGDECIMAL | 20 |
| YN_CALC_BTN | STRING | 1 |

### `ds_input` (15 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| NM_KORNAME | string | 32 |
| NO_EMP | string | 32 |
| CD_DEPT01 | string | 32 |
| CD_DEPT02 | string | 32 |
| CD_DEPT03 | string | 32 |
| CD_DEPT04 | string | 32 |
| CD_DEPT05 | STRING | 256 |
| CD_DEPT06 | STRING | 256 |
| CD_DEPT07 | STRING | 256 |
| CD_DEPT08 | STRING | 256 |
| CD_DEPT09 | STRING | 256 |
| CD_DEPT10 | STRING | 256 |
| CD_JOBRES | string | 32 |
| CD_AUTHORITY | string | 32 |
| YN_RETIRE | string | 32 |

### `ds_input1` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 사원코드 | STRING | 256 |

### `ds_input2` (4 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 항목구분코드 | STRING | 256 |

### `ds_input3` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| 사용여부 | STRING | 256 |
| 점포명 | STRING | 256 |
| teamGBN | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 폐쇄조직포함 | STRING | 256 |
| 협회등록지점장명 | STRING | 256 |

### `ds_list` (58 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| CD_PARENT | STRING | 15 |
| NO_LEVEL | BIGDECIMAL | 20 |
| CD_PROGRAMGBN | STRING | 50 |
| YN_USE | STRING | 1 |
| URL | STRING | 300 |
| NO_DISPLAY | BIGDECIMAL | 20 |
| BTN_SAVE | STRING | 1 |
| BTN_NEW | STRING | 1 |
| BTN_DEL | STRING | 1 |
| BTN_VIEW | STRING | 1 |
| BTN_PRT | STRING | 1 |
| BTN_EXCEL | STRING | 1 |
| BTN_NAM_01 | STRING | 50 |
| BTN_YN_01 | STRING | 1 |
| BTN_NAM_02 | STRING | 50 |
| BTN_YN_02 | STRING | 1 |
| BTN_NAM_03 | STRING | 50 |
| BTN_YN_03 | STRING | 1 |
| BTN_NAM_04 | STRING | 50 |
| BTN_YN_04 | STRING | 1 |
| BTN_NAM_05 | STRING | 50 |
| BTN_YN_05 | STRING | 1 |
| BTN_NAM_06 | STRING | 50 |
| BTN_YN_06 | STRING | 1 |
| BTN_NAM_07 | STRING | 50 |
| BTN_YN_07 | STRING | 1 |
| BTN_NAM_08 | STRING | 50 |
| BTN_YN_08 | STRING | 1 |
| BTN_NAM_09 | STRING | 50 |
| BTN_YN_09 | STRING | 1 |
| BTN_NAM_10 | STRING | 50 |
| BTN_YN_10 | STRING | 1 |
| BTN_NAM_11 | STRING | 50 |
| BTN_YN_11 | STRING | 1 |
| BTN_NAM_12 | STRING | 50 |
| BTN_YN_12 | STRING | 1 |
| BTN_NAM_13 | STRING | 50 |
| BTN_YN_13 | STRING | 1 |
| BTN_NAM_14 | STRING | 50 |
| BTN_YN_14 | STRING | 1 |
| BTN_NAM_15 | STRING | 50 |
| BTN_YN_15 | STRING | 1 |
| BTN_NAM_16 | STRING | 50 |
| BTN_YN_16 | STRING | 1 |
| BTN_NAM_17 | STRING | 50 |
| BTN_YN_17 | STRING | 1 |
| BTN_NAM_18 | STRING | 50 |
| BTN_YN_18 | STRING | 1 |
| BTN_NAM_19 | STRING | 50 |
| BTN_YN_19 | STRING | 1 |
| BTN_NAM_20 | STRING | 50 |
| BTN_YN_20 | STRING | 1 |
| REG_NOEMP | STRING | 10 |
| REG_DATE | DATETIME | 23 |
| EDT_NOEMP | STRING | 10 |
| EDT_DATE | DATETIME | 23 |

### `ds_magam` (6 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 점포코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 지역 | STRING | 30 |
| 데이터변경상태 | STRING | 1 |
| 마감여부 | STRING | 1 |

### `ds_result` (11 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 업적년월 | STRING | 10 |
| 점포코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 항목구분코드 | STRING | 10 |
| 항목코드 | STRING | 10 |
| 항목명 | STRING | 20 |
| 금액 | FLOAT | 30 |
| 문자 | STRING | 50 |
| 체크 | STRING | 50 |
| YN_CALC_BTN | STRING | 1 |

### `ds_total` (9 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 256 |
| 보험사코드 | STRING | 10 |
| 지급총액 | BIGDECIMAL | 20 |
| 소득금액 | BIGDECIMAL | 20 |
| 공제금액 | BIGDECIMAL | 20 |
| SENDYN | STRING | 1 |
| SAVEYN | STRING | 1 |

### `ds_tree` (9 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 직상점포코드 | STRING | 50 |
| 점포명 | STRING | 256 |
| 레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 시작일 | STRING | 256 |
| 종료일 | STRING | 256 |
| 직상점포명 | STRING | 256 |

### `ds_tree_nm` (14 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 직상점포코드 | STRING | 50 |
| 점포명 | STRING | 256 |
| 레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 시작일 | STRING | 256 |
| 종료일 | STRING | 256 |
| 직상점포명 | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 본부 | STRING | 256 |
| 지사 | STRING | 256 |
| 지점 | STRING | 256 |
| 협회등록지점장명 | STRING | 256 |

### `ds_upload_input` (2 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (32)
- `st_STitle`: 조직
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 보험사
- `stc_01`: 15
- `stc_06`: 15
- `stc_10`: 15
- `sta_cdAuthority00`: 업적년월
- `stc_07`: 15
- `sta_Search02`: 조직명
- `stc_02`: 15
- `stc_40`: 15
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3
- `stc_cdProgram`: 조직코드
- `stc_nmProgram`: 조직명
- `st_STitle00`: 총소득
- `st_STitle01`: 실적
- `stc_15`: 10
- `st_STitle00`: 소득
- `st_STitle02`: 공제
- `stc_cdParent`: 업적년월
- `stc_cdParent00`: 지급총액
- `stc_cdParent01`: 소득총액
- `stc_cdParent02`: 공제총액
- `stc_01`: 15
- `stc_cdProgram00`: 일괄 정산/마감 처리
- `stc_cdProgram01`: 수입수수료 건별 생성

### Input Controls (13)
- **Edit** (4): edt_JumpoNm, edt_cdCompany, edt_nmProgram, edt_boardId00
- **Combo** (1): cbo_Insure
- **Radio** (1): Radio00
- **CheckBox** (4): cbLife, cbFire, cbLifeJ, cbFireJ
- **MaskEdit** (3): MaskEdit00, MaskEdit01, MaskEdit02

### Combo/Radio Options
- **Radio00** (Radio): L=생보 | N=손보

### UI ↔ Dataset Bindings (6)
- `div_detail00.edt_cdCompany.value` ↔ `ds_total.점포코드`
- `div_detail00.edt_nmProgram.value` ↔ `ds_total.점포명`
- `div_detail03.edt_boardId00.value` ↔ `ds_total.업적년월`
- `div_detail03.MaskEdit00.value` ↔ `ds_total.지급총액`
- `div_detail03.MaskEdit01.value` ↔ `ds_total.소득금액`
- `div_detail03.MaskEdit02.value` ↔ `ds_total.공제금액`

### Grid Columns

**`grd_tree` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 조직명 | 점포명 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | ISRCORPCD | ISRCORPCD |  |
| 1 | 항목명 | INITEMGBCD |  |
| 1 | INITEMGBCD | INITEMGBCD |  |
| 2 | 금액 | INITEMCD |  |
| 2 | INITEMCD | INITEMCD |  |
| 3 | INITEMNM | INITEMNM |  |
| 4 | 문자 | SORTNUM |  |
| 4 | SORTNUM | SORTNUM |  |
| 5 | USEYN | USEYN |  |
| 6 | BIGO | BIGO |  |
| 7 | CSDBFAF | CSDBFAF |  |
| 8 | YN_FPTARGET | YN_FPTARGET |  |
| 9 | YN_INCOMESUM | YN_INCOMESUM |  |
| 10 | YN_RETURNSUM | YN_RETURNSUM |  |
|  | NO | 일련번호 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 항목명 | 항목명 |  |
| 2 | 금액 | (expr) |  |
|  | NO | 일련번호 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 항목명 | 항목명 |  |
| 2 | 금액 | (expr) |  |
|  | NO | 일련번호 |  |

### Buttons (27)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Btn_All_Add`: **전체추가** → `div_detail01_Btn_All_Add_onclick`
- `Btn_Del`: **행삭제** → `div_detail01_Btn_Del_onclick`
- `Btn_All_Add00`: **전체추가** → `div_detail02_Btn_All_Add_onclick`
- `Btn_Del00`: **행삭제** → `div_detail02_Btn_Del_onclick`
- `Btn_Del01`: **행삭제** → `div_detail04_Btn_Del_onclick`
- `Btn_All_Add01`: **전체추가** → `div_detail04_Btn_All_Add_onclick`
- `btn_00`: **자동차 일괄5**
- `btn_01`: **지역시상 일괄4** → `div_detail00_btn_10_onclick`
- `btn_02`: **FP시상 일괄3** → `div_detail00_btn_8_onclick`
- `btn_03`: **지사시상 일괄2** → `div_detail00_btn_6_onclick`
- `btn00`: **배출이전 일괄6** → `div_detail00_btn22_onclick`
- `Btn_Pay_Proc`: **수입수수료 집계** → `div_detail05_Btn_Pay_Proc_onclick`
- `Btn_ALL_Del`: **전체삭제(초기화)** → `div_detail05_Btn_ALL_Del_onclick`
- `Btn_Batch_Mgm`: **일괄마감** → `div_detail05_Btn_Batch_Mgm_onclick`
- `Btn_Batch_Proc`: **일괄정산** → `div_detail05_Btn_Batch_Proc_onclick`
- `Btn_Total_Proc`: **총소득재생성** → `div_detail05_Btn_Total_Proc_onclick`
- `Btn_Indiv_Proc`: **개별정산** → `div_detail05_Btn_Indiv_Proc_onclick`
- `Btn_Indiv_Mgm`: **개별마감** → `div_detail05_Btn_Indiv_Mgm_onclick`
- `Btn_REDIST_Proc`: **재분배정산** → `div_detail05_Btn_REDIST_Proc_onclick`
- _... and 2 more_

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[business]** `` → 삭제
- **[required]** `!(Base.isEmpty(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text)))) Modif` → 엑셀
