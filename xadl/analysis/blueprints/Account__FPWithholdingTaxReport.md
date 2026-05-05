# Account\FPWithholdingTaxReport.xfdl

## API Calls (6)

**1. line 64** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 113** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 237** — callback: `fn_afterCloseInfo`
- inDatasets: ds_in_close=ds_input
- outDatasets: ds_chkYN=ds_out_close

**4. line 449** — callback: `fn_afterExcel`
- args: `"업적년월="+sDate+" 사원코드="+sNo_Emp`
- outDatasets: ds_excel=ds_output

**5. line 557** — callback: `fn_search`
- args: `"업적년월="+sDate+" 점포코드="+sDeptCd`

**6. line 675** — callback: ``
- args: `"ACCYYMM="+sDate+" CD_BRANCH="+aData[2].code`

## DTOs (Datasets)

### `ds_chkYN` (2 cols)

| Column | Type | Size |
|---|---|---|
| YN_CLOSE_BANK | STRING | 256 |
| YN_CLOSE_WONCHUN | STRING | 256 |

### `ds_excel` (10 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 주민번호 | STRING | 13 |
| ACC_AMOUNT | BIGDECIMAL | 20 |
| ACC_TAX | BIGDECIMAL | 20 |
| ADD_NOTAX | BIGDECIMAL | 20 |
| SND_AMOUNT | BIGDECIMAL | 20 |
| RGOD_AMOUNT | BIGDECIMAL | 20 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 업적년월 | STRING | 12 |
| 사원코드 | STRING | 20 |

### `ds_list` (23 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 6 |
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| ADD_AMOUNT | BIGDECIMAL | 20 |
| GOD_AMOUNT | BIGDECIMAL | 20 |
| BRGOD_AMOUNT | BIGDECIMAL | 20 |
| CD_BRANCH | STRING | 10 |
| 지점명 | STRING | 50 |
| NO_RES | STRING | 13 |
| ACC_AMOUNT | BIGDECIMAL | 20 |
| ACC_TAX | BIGDECIMAL | 20 |
| RISKSUF_AMOUNT | FLOAT | 256 |
| RISKSUF_TAX | FLOAT | 256 |
| ADD_NOTAX | BIGDECIMAL | 20 |
| SND_AMOUNT | BIGDECIMAL | 20 |
| ADD_TAX | BIGDECIMAL | 20 |
| SND_TOTAL | BIGDECIMAL | 20 |
| GOD_TAX | BIGDECIMAL | 20 |
| BRGOD_TAX | BIGDECIMAL | 20 |
| TOT_AMOUNT | BIGDECIMAL | 20 |
| BIGODESC | STRING | 100 |
| SD_CLOSE | STRING | 1 |
| WH_CLOSE | STRING | 1 |

### `ds_tmp_list` (7 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| ADD_AMOUNT | BIGDECIMAL | 20 |
| GOD_AMOUNT | BIGDECIMAL | 20 |
| BRGOD_AMOUNT | BIGDECIMAL | 20 |
| 주민번호 | STRING | 20 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (17)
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
- `sta_FP`: 사원
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_02`: 10
- `stc_23`: 5
- `st_STitle`: 원천징수용 추가수수료

### Input Controls (3)
- **Edit** (2): edt_FPcd, edt_FPnm
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): A=보기 | B=닫기

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원번호 |  |  |
| 2 | 사원명 |  |  |
| 3 | 추가수수료 |  |  |
| 4 | 원수사물품시상 |  |  |
| 5 | 점포물품시상 |  |  |
|  | 업적년월 |  |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | ACCYYMM | ####-## |
| 2 | 원천징수 대상 FP | 지점명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사번 | NO_EMP |  |
| 5 | 성명 | NM_KORNAME |  |
| 6 | 주민번호 | NO_RES | expr:NO_RES == '' ? '':'######-{#######}' |
| 7 | 정산분 | ACC_AMOUNT |  |
| 7 |   정산금액  (과세표준) | ACC_AMOUNT |  |
| 8 | 원천징수(3.3%) | ACC_TAX |  |
| 9 | 세후가감 | ADD_NOTAX |  |
| 10 | 1차 송금액 | SND_AMOUNT |  |
| 11 | 추가 제지원 | ADD_AMOUNT |  |
| 11 | 지원비 | ADD_AMOUNT |  |
| 12 | 원천징수(3.3%) | ADD_TAX |  |
| 13 | 총지급수수료 | SND_TOTAL |  |
| 14 | 보험사시상귀속 | GOD_AMOUNT |  |
| 14 | 시상금액 | GOD_AMOUNT |  |
| 15 | 원천징수(3.3%) | GOD_TAX |  |
| 16 | 점포시상귀속 | BRGOD_AMOUNT |  |
| 16 | 시상금액 | BRGOD_AMOUNT |  |
| 17 | 원천징수(3.3%) | BRGOD_TAX |  |
| 18 | 귀속확정액 | TOT_AMOUNT |  |
| 19 | 비고 | BIGODESC |  |
|  | No |  |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | 업적년월 | 업적년월 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | ADD_AMOUNT | ADD_AMOUNT |  |
| 4 | GOD_AMOUNT | GOD_AMOUNT |  |
| 5 | BRGOD_AMOUNT | BRGOD_AMOUNT |  |
| 6 | 주민번호 | 주민번호 |  |

### Buttons (13)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_03`: **자료생성** → `btn_03_onclick`
- `btn_04`: **등록마감** → `btn_close`
- `btn_05`: **원천징수용 추가수수료 엑셀 업로드** → `btn_ExcelUP_onclick`
- `btn_06`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(aData[2].code)` → 마감할 지점을 선택하세요
