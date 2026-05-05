# Pay\PayUploadList.xfdl

## API Calls (3)

**1. line 139** — callback: `fn_AftergetUploadList`
- args: `"업적년월="+chkdate+" 테이블명="+sTblNm+" 매칭여부=00 시작회차="+sTime_S+
		 " 종료회차="+sTime_E+" 증권번호="+sContractNo+" 점포코드="+sDeptCd+" 조회구분="+sWorkGbn+
		 " 조회시작년월="+sYYMM_S+" 조회종료년월="+sYYMM_E+" 점포명="+sJumpoNam`
- outDatasets: ds_rtnList=ds_output

**2. line 342** — callback: ``
- args: `MOD=CONT_ALL CL_CODE=IS74`
- outDatasets: ds_IS74=ds_output

**3. line 364** — callback: `fn_afternapbang`
- args: `"보험사코드="+sInsure`
- outDatasets: ds_napbang=ds_output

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

### `ds_RAW_data` (100 cols)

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

### `ds_grdCombo` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_input` (2 cols)

| Column | Type | Size |
|---|---|---|
| 테이블명 | string | 30 |
| 마감년월 | string | 6 |

### `ds_input_raw` (3 cols)

| Column | Type | Size |
|---|---|---|
| 마감일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 테이블명 | STRING | 256 |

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

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (34)
- `sta_dept`: 점포
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_01`: 15
- `stc_06`: 15
- `sta_cdJobres`: 회차
- `stc_07`: 15
- `sta_ynRetire`: 증권번호
- `stc_10`: 15
- `Static00`: ~
- `stc_02`: 15
- `stc_03`: 15
- `sta_ynRetire00`: 엑셀시트
- `stc_04`: 15
- `stc_05`: 5
- `sta_cdAuthority00`: 보험사
- `stc_11`: 15
- `sta_cdAuthority02`: 조회년월
- `stc_12`: 10
- `stc_13`: 15
- `stc_14`: 15
- `stc_16`: 15
- `stc_17`: 15
- `sta_Search02`: 점포명
- `stc_18`: 15
- `st_STitle00`: 추출결과 리스트
- `stc_40`: 15
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `sta_date`: 소계
- `stc_03`: 15

### Input Controls (8)
- **Edit** (4): edt_ContractNo, edt_Time_s, edt_Time_e, edt_JumpoNm
- **Combo** (2): Combo00, Combo01
- **Radio** (2): Radio00, Radio00

### Combo/Radio Options
- **Radio00** (Radio): L=생보 | N=손보 | 보기=보기 | 숨김=숨김

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `Btn_Gugan_Search`: **구간조회** → `div_search_Btn_Gugan_Search_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (5)

- **[required]** `Base.isEmpty(sInsure)` → 보험사를 선택하세요.
- **[required]** `Base.isEmpty(sTblNm)` → 정산항목을 선택하세요.
- **[required]** `Base.isEmpty(sInsure)` → 보험사를 선택하세요.
- **[required]** `Base.isEmpty(sTblNm)` → 정산항목을 선택하세요.
- **[business]** `` → 출력
