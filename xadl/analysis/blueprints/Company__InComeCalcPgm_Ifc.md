# Company\InComeCalcPgm_Ifc.xfdl

## API Calls (6)

**1. line 125** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_result=ds_output

**2. line 163** — callback: `fn_afterSearchEx`
- inDatasets: ds_input=ds_input
- outDatasets: ds_income=ds_output

**3. line 193** — callback: `fn_afterSearchDt`
- inDatasets: ds_input=ds_input
- outDatasets: ds_deduct=ds_output

**4. line 305** — callback: `fn_upload_check_result`
- inDatasets: ds_input=ds_upload_input:A
- outDatasets: ds_upload_result=ds_output

**5. line 395** — callback: `fn_CallBackIncomeBatch`
- inDatasets: ds_input=ds_input

**6. line 421** — callback: `fn_CallBackIncomeEtc`
- args: `"업적년월="+sDate+" 업무구분="+gbn+" 보험사코드="+insCd`

## DTOs (Datasets)

### `ds_authCheck` (1 cols)

| Column | Type | Size |
|---|---|---|
| 수수료담당자여부 | STRING | 256 |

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

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 테이블명 | STRING | 256 |

### `ds_input1` (2 cols)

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

### `ds_input3` (7 cols)

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| 사용여부 | STRING | 256 |
| 점포명 | STRING | 256 |
| teamGBN | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 폐쇄조직포함 | STRING | 256 |
| 협회등록지점장명 | STRING | 256 |

### `ds_insCdLife` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

### `ds_insCdNonLife` (2 cols)

| Column | Type | Size |
|---|---|---|
| CD_CODE | STRING | 256 |
| NM_CODE | STRING | 256 |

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

### `ds_result00` (6 cols)

| Column | Type | Size |
|---|---|---|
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

## UI Components

### Labels (12)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_cdAuthority`: 업적년월
- `stc_06`: 15
- `stc_02`: 20
- `st_STitle01`: 소득
- `st_STitle02`: 수입수수료 상세내역
- `st_STitle00`: 예외처리(수입)
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15

### Input Controls (2)
- **Radio** (2): rdo_life, rdo_nonLife

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | ISRCORPCD | ISRCORPCD |  |
| 1 | 항목명 | INITEMGBCD |  |
| 1 | INITEMGBCD | INITEMGBCD |  |
| 2 | 금액 | INITEMCD |  |
| 2 | INITEMCD | INITEMCD |  |
| 3 | INITEMNM | INITEMNM |  |
| 4 | SORTNUM | SORTNUM |  |
| 5 | USEYN | USEYN |  |
| 6 | BIGO | BIGO |  |
| 7 | CSDBFAF | CSDBFAF |  |
| 8 | YN_FPTARGET | YN_FPTARGET |  |
| 9 | YN_INCOMESUM | YN_INCOMESUM |  |
| 10 | YN_RETURNSUM | YN_RETURNSUM |  |
|  | NO |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 항목명 | 항목명 |  |
| 2 | 금액 | 금액 |  |
|  | NO |  |  |

### Buttons (19)
- `Btn_Batch_Proc`: **보험사별 정산** → `div_detail05_Btn_Batch_Proc_onclick`
- `Btn_Pay_ProcAll`: **수입수수료 전체 집계** → `div_detail05_Btn_Pay_ProcAll_onclick`
- `Btn_Pay_ProcIns`: **보험사별 수입수수료 집계** → `div_detail05_Btn_Pay_ProcAll_onclick`
- `btn_detailSearch`: **상세내역 조회** → `div_detail01_btn_detailSearch_onclick`
- `btn_downExcel`: ** 엑셀 다운받기** → `fn_excelDown`
- `btn_downExcel00`: ** 엑셀 다운받기** → `fn_excelDown`
- `btn_downExcel01`: ** 엑셀 다운받기** → `fn_excelDown`
- `btn_dwnCSV`: ** csv 내려받기** → `fn_excelDown`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Btn_Total_Proc`: **총소득재생성** → `div_detail05_Btn_Total_Proc_onclick`
- `Btn_Indiv_Proc`: **개별정산** → `div_detail05_Btn_Indiv_Proc_onclick`
- `Btn_Indiv_Mgm`: **개별마감** → `div_detail05_Btn_Indiv_Mgm_onclick`
- `Btn_REDIST_Proc`: **재분배정산** → `div_detail05_Btn_REDIST_Proc_onclick`
- `Btn_FPBatch_Proc`: **환산방식 집계** → `fn_FPBatch_Proc`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (5)

- **[required]** `Base.isEmpty(sInsureCd)` → 보험사를 선택하세요.
- **[required]** `Base.isEmpty(sInsureCd)` → 보험사를 선택하세요.
- **[range]** `ds_result.rowcount <= 0` → 보험사 소득 조회 후 상세내역 보기가 가능합니다.
- **[required]** `Base.isEmpty(fn_insReturn("value"))` → 보험사를 선택하세요.
- **[required]** `Base.isEmpty(sInsureCd)` → 보험사 정보가 없습니다.
