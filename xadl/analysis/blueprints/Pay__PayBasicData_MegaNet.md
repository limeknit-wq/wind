# Pay\PayBasicData_MegaNet.xfdl

## API Calls (5)

**1. line 143** — callback: `"fn_afterSearch"+gbn`
- inDatasets: ds_input=ds_input
- outDatasets: ds+"=ds_output"

**2. line 191** — callback: `fn_afterSave`
- args: `"테이블명=" + tableNM`
- inDatasets: ds_input=ds_basicData:U

**3. line 227** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_SonboData:U

**4. line 336** — callback: `fn_afterSet`
- args: `"업적년월=" + sMonth`

**5. line 441** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_basicCode=ds_output

## DTOs (Datasets)

### `ds_IS74` (17 cols)

| Column | Type | Size |
|---|---|---|
| CL_CODE | STRING | 10 |
| CD_CODE | STRING | 10 |
| NM_CODE | STRING | 40 |
| NM_REMARK | STRING | 200 |
| YN_USE | STRING | 1 |
| STR_RELATION1 | STRING | 60 |
| STR_RELATION2 | STRING | 60 |
| STR_RELATION3 | STRING | 60 |
| STR_RELATION4 | STRING | 60 |
| STR_RELATION5 | STRING | 60 |
| STR_RELATION6 | STRING | 60 |
| NUM_RELATION1 | BIGDECIMAL | 20 |
| NUM_RELATION2 | BIGDECIMAL | 20 |
| NUM_RELATION3 | BIGDECIMAL | 20 |
| NUM_RELATION4 | BIGDECIMAL | 20 |
| YN_SYSTEM | STRING | 1 |
| NO_SORT | INT | 11 |

### `ds_RAW_data` (1 cols)

| Column | Type | Size |
|---|---|---|
| 컬럼명 | STRING | 256 |

### `ds_SonboData` (5 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 제휴사 | STRING | 256 |
| 수수료명 | STRING | 256 |
| 구분코드 | STRING | 256 |
| 기준실적 | STRING | 256 |

### `ds_basicCode` (4 cols)

| Column | Type | Size |
|---|---|---|
| 컬럼명 | STRING | 256 |
| 컬럼아이디 | STRING | 256 |
| 테이블명 | STRING | 256 |
| 컬럼_체크 | STRING | 2 |

### `ds_basicCode00` (3 cols)

| Column | Type | Size |
|---|---|---|
| 컬럼명 | STRING | 256 |
| 컬럼아이디 | STRING | 256 |
| 테이블명 | STRING | 256 |

### `ds_basicData` (26 cols)

| Column | Type | Size |
|---|---|---|
| Column0 | STRING | 256 |
| Column1 | STRING | 256 |
| Column2 | STRING | 256 |
| Column3 | STRING | 256 |
| Column4 | STRING | 256 |
| Column5 | STRING | 256 |
| Column6 | STRING | 256 |
| Column7 | STRING | 256 |
| Column8 | STRING | 256 |
| Column9 | STRING | 256 |
| Column10 | STRING | 256 |
| Column11 | STRING | 256 |
| Column12 | STRING | 256 |
| Column13 | STRING | 256 |
| Column14 | STRING | 256 |
| Column15 | STRING | 256 |
| Column16 | STRING | 256 |
| Column17 | STRING | 256 |
| Column18 | STRING | 256 |
| Column19 | STRING | 256 |
| Column20 | STRING | 256 |
| Column21 | STRING | 256 |
| Column22 | STRING | 256 |
| Column23 | STRING | 256 |
| Column24 | STRING | 256 |
| Column25 | STRING | 256 |

### `ds_calcData` (26 cols)

| Column | Type | Size |
|---|---|---|
| Column0 | STRING | 256 |
| Column1 | STRING | 256 |
| Column2 | STRING | 256 |
| Column3 | STRING | 256 |
| Column4 | STRING | 256 |
| Column5 | STRING | 256 |
| Column6 | STRING | 256 |
| Column7 | STRING | 256 |
| Column8 | STRING | 256 |
| Column9 | STRING | 256 |
| Column10 | STRING | 256 |
| Column11 | STRING | 256 |
| Column12 | STRING | 256 |
| Column13 | STRING | 256 |
| Column14 | STRING | 256 |
| Column15 | STRING | 256 |
| Column16 | STRING | 256 |
| Column17 | STRING | 256 |
| Column18 | STRING | 256 |
| Column19 | STRING | 256 |
| Column20 | STRING | 256 |
| Column21 | STRING | 256 |
| Column22 | STRING | 256 |
| Column23 | STRING | 256 |
| Column24 | STRING | 256 |
| Column25 | STRING | 256 |

### `ds_grdCombo` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 테이블명 | string | 30 |
| 업적년월 | string | 6 |
| GBN | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `ds_input_raw` (3 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 테이블명 | STRING | 256 |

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

### `ds_makeSP` (1 cols)

| Column | Type | Size |
|---|---|---|
| 프로시져명 | STRING | 256 |

### `ds_output_list` (100 cols)

| Column | Type | Size |
|---|---|---|
| Column0 | STRING | 256 |
| Column1 | STRING | 256 |
| Column2 | STRING | 256 |
| Column3 | STRING | 256 |
| Column4 | STRING | 256 |
| Column5 | STRING | 256 |
| Column6 | STRING | 256 |
| Column7 | STRING | 256 |
| Column8 | STRING | 256 |
| Column9 | STRING | 256 |
| Column10 | STRING | 256 |
| Column11 | STRING | 256 |
| Column12 | STRING | 256 |
| Column13 | STRING | 256 |
| Column14 | STRING | 256 |
| Column15 | STRING | 256 |
| Column16 | STRING | 256 |
| Column17 | STRING | 256 |
| Column18 | STRING | 256 |
| Column19 | STRING | 256 |
| Column20 | STRING | 256 |
| Column21 | STRING | 256 |
| Column22 | STRING | 256 |
| Column23 | STRING | 256 |
| Column24 | STRING | 256 |
| Column25 | STRING | 256 |
| Column26 | STRING | 256 |
| Column27 | STRING | 256 |
| Column28 | STRING | 256 |
| Column29 | STRING | 256 |
| Column30 | STRING | 256 |
| Column31 | STRING | 256 |
| Column32 | STRING | 256 |
| Column33 | STRING | 256 |
| Column34 | STRING | 256 |
| Column35 | STRING | 256 |
| Column36 | STRING | 256 |
| Column37 | STRING | 256 |
| Column38 | STRING | 256 |
| Column39 | STRING | 256 |
| Column40 | STRING | 256 |
| Column41 | STRING | 256 |
| Column42 | STRING | 256 |
| Column43 | STRING | 256 |
| Column44 | STRING | 256 |
| Column45 | STRING | 256 |
| Column46 | STRING | 256 |
| Column47 | STRING | 256 |
| Column48 | STRING | 256 |
| Column49 | STRING | 256 |
| Column50 | STRING | 256 |
| Column51 | STRING | 256 |
| Column52 | STRING | 256 |
| Column53 | STRING | 256 |
| Column54 | STRING | 256 |
| Column55 | STRING | 256 |
| Column56 | STRING | 256 |
| Column57 | STRING | 256 |
| Column58 | STRING | 256 |
| Column59 | STRING | 256 |
| Column60 | STRING | 256 |
| Column61 | STRING | 256 |
| Column62 | STRING | 256 |
| Column63 | STRING | 256 |
| Column64 | STRING | 256 |
| Column65 | STRING | 256 |
| Column66 | STRING | 256 |
| Column67 | STRING | 256 |
| Column68 | STRING | 256 |
| Column69 | STRING | 256 |
| Column70 | STRING | 256 |
| Column71 | STRING | 256 |
| Column72 | STRING | 256 |
| Column73 | STRING | 256 |
| Column74 | STRING | 256 |
| Column75 | STRING | 256 |
| Column76 | STRING | 256 |
| Column77 | STRING | 256 |
| Column78 | STRING | 256 |
| Column79 | STRING | 256 |
| Column80 | STRING | 256 |
| Column81 | STRING | 256 |
| Column82 | STRING | 256 |
| Column83 | STRING | 256 |
| Column84 | STRING | 256 |
| Column85 | STRING | 256 |
| Column86 | STRING | 256 |
| Column87 | STRING | 256 |
| Column88 | STRING | 256 |
| Column89 | STRING | 256 |
| Column90 | STRING | 256 |
| Column91 | STRING | 256 |
| Column92 | STRING | 256 |
| Column93 | STRING | 256 |
| Column94 | STRING | 256 |
| Column95 | STRING | 256 |
| Column96 | STRING | 256 |
| Column97 | STRING | 256 |
| Column98 | STRING | 256 |
| Column99 | STRING | 256 |

### `ds_pattern` (7 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 테이블명 | STRING | 256 |
| 항목명 | STRING | 256 |
| 수입위치 | STRING | 256 |
| 엑셀위치 | STRING | 256 |
| 엑셀항목명 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

### `ds_result_txt` (1 cols)

| Column | Type | Size |
|---|---|---|
| 결과 | STRING | 256 |

### `ds_susuBasic_mst` (58 cols)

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

### `ds_upload_input` (2 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 테이블명 | STRING | 256 |

### `ds_work_list` (10 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | string | 32 |
| 테이블명 | STRING | 256 |
| 정산항목 | STRING | 256 |
| 파일명 | string | 32 |
| 시트번호 | string | 32 |
| 시트명 | string | 32 |
| 계약상세정보 | STRING | 100 |
| 업적년월 | string | 32 |
| 작업일자 | STRING | 256 |
| CHK | STRING | 256 |

### `ds_work_listAll` (10 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | string | 32 |
| 테이블명 | STRING | 256 |
| 정산항목 | STRING | 256 |
| 파일명 | string | 32 |
| 시트번호 | string | 32 |
| 시트명 | string | 32 |
| 계약상세정보 | STRING | 100 |
| 업적년월 | string | 32 |
| 작업일자 | STRING | 256 |
| CHK | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (22)
- `st_STitle`: 기초자료설정
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_06`: 15
- `stc_01`: 20
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3
- `sta_ynRetire`: 컬럼명
- `sta_ynRetire00`: 데이터유형
- `stc_10`: 15
- `stc_00`: 15
- `stc_15`: 10
- `st_STitle00`: 실적 및 성적
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `st_STitle01`: 손해보험 기준율
- `stc_02`: 10
- `sta_gridListCnt02`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Input Controls (4)
- **Edit** (1): Edit00
- **Combo** (1): Combo00
- **Radio** (2): rdo_life, rdo_nonLife

### Combo/Radio Options
- **Combo00** (Combo): 문자10=문자형(10) | 문자50=문자형(50) | 문자100=문자형(100) | 문자200=문자형(200) | 숫자=숫자형 | 소수=소숫점 | 날짜=날짜형

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 컬럼명 | 컬럼명 |  |
|  |  | 컬럼_체크 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | Column1 | Column1 |  |
| 2 | Column2 | Column2 |  |
| 3 | Column3 | Column3 |  |
| 4 | Column4 | Column4 |  |
| 5 | Column5 | Column5 |  |
| 6 | Column6 | Column6 |  |
| 7 | Column7 | Column7 |  |
| 8 | Column8 | Column8 |  |
| 9 | Column9 | Column9 |  |
| 10 | Column10 | Column10 |  |
| 11 | Column11 | Column11 |  |
| 12 | Column12 | Column12 |  |
| 13 | Column13 | Column13 |  |
| 14 | Column14 | Column14 |  |
| 15 | Column15 | Column15 |  |
| 16 | Column16 | Column16 |  |
| 17 | Column17 | Column17 |  |
| 18 | Column18 | Column18 |  |
| 19 | Column19 | Column19 |  |
| 20 | Column20 | Column20 |  |
| 21 | Column21 | Column21 |  |
| 22 | Column22 | Column22 |  |
| 23 | Column23 | Column23 |  |
| 24 | Column24 | Column24 |  |
| 25 | Column25 | Column25 |  |
|  | Column0 | Column0 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사 | 제휴사 |  |
| 2 | 수수료명 | 수수료명 |  |
| 3 | 구분코드 | 구분코드 |  |
| 4 | 기준실적 | 기준실적 | 0.000 |
|  | 업적년월 | 업적년월 | yyyy-MM |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | Column1 | Column1 |  |
| 2 | Column2 | Column2 |  |
| 3 | Column3 | Column3 |  |
| 4 | Column4 | Column4 |  |
| 5 | Column5 | Column5 |  |
| 6 | Column6 | Column6 |  |
| 7 | Column7 | Column7 |  |
| 8 | Column8 | Column8 |  |
| 9 | Column9 | Column9 |  |
| 10 | Column10 | Column10 |  |
| 11 | Column11 | Column11 |  |
| 12 | Column12 | Column12 |  |
| 13 | Column13 | Column13 |  |
| 14 | Column14 | Column14 |  |
| 15 | Column15 | Column15 |  |
| 16 | Column16 | Column16 |  |
| 17 | Column17 | Column17 |  |
| 18 | Column18 | Column18 |  |
| 19 | Column19 | Column19 |  |
| 20 | Column20 | Column20 |  |
| 21 | Column21 | Column21 |  |
| 22 | Column22 | Column22 |  |
| 23 | Column23 | Column23 |  |
| 24 | Column24 | Column24 |  |
| 25 | Column25 | Column25 |  |
|  | Column0 | Column0 |  |

### Buttons (20)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_11`: **일괄생성** → `fn_RawUpload`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `Button00`: ** 컬럼 생성** → `div_addColumn_Button00_onclick`
- `Button01`: **취  소** → `div_addColumn_Button01_onclick`
- `Button00`: ** 컬럼삭제** → `div_delColumn_Button00_onclick`
- `Button01`: **취 소** → `div_delColumn_Button01_onclick`
- `btn_add`: **추가** → `btn_add_onclick`
- `btn_01`: **저장** → `fn_calcSave`
- `btn_sonboSave`: **저장** → `fn_sonboSave`
- `btn_add00`: **행추가** → `btn_add00_onclick`
- `btn_del00`: **행삭제** → `btn_del00_onclick`
- `btn_02`: **저장** → `fn_basicSave`
- `btn_add01`: **추가** → `btn_07_onclick`
- `btn_del01`: **행삭제** → `Div00_btn_del01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[required]** `Base.isEmpty(insCd)` → 보험사를 선택하세요.
- **[required]** `Base.isEmpty(tableNM)` → 테이블명이 없습니다.
