# Pay\PayUpload_PayOut.xfdl

## API Calls (20)

**1. line 136** — callback: `fn_afterSearch`
- args: `"CD_DEPT="+sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tree=ds_output

**2. line 157** — callback: `fn_afterSearchMnu`
- args: `"NO_EMP="+sNoEmp`
- outDatasets: ds_list=ds_output

**3. line 266** — callback: `fn_afterSave`
- args: `"등록사원코드="+fv_NO_EMP`
- inDatasets: ds_input=ds_work_list:U

**4. line 408** — callback: ``
- args: `MOD=CONT_ALL CL_CODE=IS74`
- outDatasets: ds_IS74=ds_output

**5. line 695** — callback: ``
- outDatasets: ds_WSSCD=ds_output_insure

**6. line 881** — callback: `fn_callback_upload_final`
- args: `"업적년월="+chkdate+		
  			 " 보험사코드="+insuCode+
 			 " 테이블명="+tbName`
- inDatasets: ds_input=ds_input_raw:A

**7. line 927** — callback: `fn_callback_upload_final_check_result`
- inDatasets: ds_input=ds_upload_input:A
- outDatasets: ds_upload_result=ds_output

**8. line 996** — callback: `after_getWorkList`
- args: `"보험사코드="+sInsuCode+" 테이블명="+tblNm`
- outDatasets: ds_work_list=ds_output, ds_basicCode=ds_output2, ds_table=ds_output3

**9. line 1032** — callback: ``
- args: `"보험사코드="+sInsuCode+" 테이블명="+sTblNm`
- outDatasets: ds_pattern=ds_output

**10. line 1061** — callback: `fn_afterSave_getPattern`
- args: `"보험사코드="+div_search.Combo00.value+	
			 " 테이블명="+ds_work_list.getColumn(ds_work_list.rowposition,"테이블명")+		
			 " 등록사원코드="+fv_NO_EMP`
- inDatasets: ds_input=ds_pattern:U

**11. line 1101** — callback: `fn_AftergetUploadList`
- args: `"업적년월="+chkdate+" 테이블명="+sTblNm+" 매칭여부="+sChkGbn+" 시작회차="+sTime_S+
		 " 종료회차="+sTime_E+" 증권번호="+sContractNo+" 점포코드="+sDeptCd`
- outDatasets: ds_rtnList=ds_output

**12. line 1272** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_dept_mst:U

**13. line 1450** — callback: `fn_afterSave`
- args: `" SP="+spName`
- inDatasets: =ds_input

**14. line 1676** — callback: `fn_afterSave_Fix`
- args: `"업적년월="+chkdate+" 보험사코드="+sInsuCode+" 테이블명="+tbName`

**15. line 1745** — callback: `fn_afterSave_mkField`
- args: `"테이블명="+sTbName+" 항목명="+sFieldNm+" 항목타입="+sFieldType`

**16. line 1757** — callback: `fn_afterDel2`
- args: `"tbl="+sTblNm+
		 " edate="+sEdate`
- outDatasets: ds_list=ds_output

**17. line 1905** — callback: `fn_afterDel2`
- args: `"tbl="+sTblNm+
				 " edate="+sEdate`
- outDatasets: ds_list=ds_output

**18. line 1931** — callback: `fn_afterDel`
- args: `"테이블명="+sTblNm+	
				 " 일련번호"+iSeqNo`
- inDatasets: ds_input=ds_rtnList:U

**19. line 1969** — callback: ``

**20. line 2067** — callback: `fn_afterSave_mkField`
- args: `테이블명="+sTbName+" 항목명="+sFieldNm+" 항목타입=DEL`

## DTOs (Datasets)

### `ds_IS00` (17 cols)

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

### `ds_gbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| CODE | STRING | 256 |
| DATA | STRING | 256 |

### `ds_grdCombo` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 테이블명 | string | 30 |
| 업적년월 | string | 6 |

### `ds_input_raw` (3 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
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

### `ds_table` (1 cols)

| Column | Type | Size |
|---|---|---|
| 테이블명 | STRING | 256 |

### `ds_upload_input` (2 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 테이블명 | STRING | 256 |

### `ds_work_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | string | 32 |
| 구분 | STRING | 10 |
| 정산항목 | STRING | 256 |
| 테이블명 | STRING | 256 |
| 파일명 | string | 32 |
| 시트번호 | string | 32 |
| 시트명 | string | 32 |
| 계약상세정보 | STRING | 100 |
| 업적년월 | string | 32 |
| 작업일자 | STRING | 256 |
| CHK | STRING | 256 |
| SEQ | STRING | 256 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (33)
- `st_STitle`: 보험사명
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
- `stc_08`: 15
- `sta_ynRetire`: 증권번호
- `stc_10`: 15
- `Static00`: ~
- `stc_02`: 15
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3
- `stc_09`: 20
- `stc_35`: 10
- `stc_23`: 5
- `stc_01`: 3
- `st_STitle`: 정산항목 추출
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `st_STitle00`: 항목 추출 리스트
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]
- `st_STitle00`: 추출결과 리스트
- `sta_ynRetire`: 컬럼명
- `sta_ynRetire00`: 데이터유형
- `stc_10`: 15
- `stc_00`: 15
- `stc_15`: 10

### Input Controls (9)
- **Edit** (4): edt_ContractNo, edt_Time_s, edt_Time_e, Edit00
- **Combo** (2): Combo00, Combo00
- **Radio** (2): Radio00, Radio00
- **CheckBox** (1): chkgbn

### Combo/Radio Options
- **Combo00** (Combo): 문자10=문자형(10) | 문자50=문자형(50) | 문자100=문자형(100) | 문자200=문자형(200) | 숫자=숫자형 | 소수=소숫점 | 날짜=날짜형
- **Radio00** (Radio): L=생보 | N=손보 | 00=매칭+비매칭 | 01=증번미매칭 | 02=계약상태미매칭

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수입 | 컬럼명 |  |
| 1 | 컬럼명 | 컬럼명 |  |
| 2 | 엑셀 | 엑셀위치 |  |
| 3 | 엑셀항목명 | 엑셀항목명 |  |
|  | 항목명 | 컬럼_체크 |  |
|  | 업로드 처리 결과 | 컬럼_체크 |  |
|  |  | 컬럼_체크 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | Column0 | Column0 |  |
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
| 26 | Column26 | Column26 |  |
| 27 | Column27 | Column27 |  |
| 28 | Column28 | Column28 |  |
| 29 | Column29 | Column29 |  |
| 30 | Column30 | Column30 |  |
| 31 | Column31 | Column31 |  |
| 32 | Column32 | Column32 |  |
| 33 | Column33 | Column33 |  |
| 34 | Column34 | Column34 |  |
| 35 | Column35 | Column35 |  |
| 36 | Column36 | Column36 |  |
| 37 | Column37 | Column37 |  |
| 38 | Column38 | Column38 |  |
| 39 | Column39 | Column39 |  |
| 40 | Column40 | Column40 |  |
| 41 | Column41 | Column41 |  |
| 42 | Column42 | Column42 |  |
| 43 | Column43 | Column43 |  |
| 44 | Column44 | Column44 |  |
| 45 | Column45 | Column45 |  |
| 46 | Column46 | Column46 |  |
| 47 | Column47 | Column47 |  |
| 48 | Column48 | Column48 |  |
| 49 | Column49 | Column49 |  |
| 50 | Column50 | Column50 |  |
| 51 | Column51 | Column51 |  |
| 52 | Column52 | Column52 |  |
| 53 | Column53 | Column53 |  |
| 54 | Column54 | Column54 |  |
| 55 | Column55 | Column55 |  |
| 56 | Column56 | Column56 |  |
| 57 | Column57 | Column57 |  |
| 58 | Column58 | Column58 |  |
| 59 | Column59 | Column59 |  |
| 60 | Column60 | Column60 |  |
| 61 | Column61 | Column61 |  |
| 62 | Column62 | Column62 |  |
| 63 | Column63 | Column63 |  |
| 64 | Column64 | Column64 |  |
| 65 | Column65 | Column65 |  |
| 66 | Column66 | Column66 |  |
| 67 | Column67 | Column67 |  |
| 68 | Column68 | Column68 |  |
| 69 | Column69 | Column69 |  |
| 70 | Column70 | Column70 |  |
| 71 | Column71 | Column71 |  |
| 72 | Column72 | Column72 |  |
| 73 | Column73 | Column73 |  |
| 74 | Column74 | Column74 |  |
| 75 | Column75 | Column75 |  |
| 76 | Column76 | Column76 |  |
| 77 | Column77 | Column77 |  |
| 78 | Column78 | Column78 |  |
| 79 | Column79 | Column79 |  |
| 80 | Column80 | Column80 |  |
| 81 | Column81 | Column81 |  |
| 82 | Column82 | Column82 |  |
| 83 | Column83 | Column83 |  |
| 84 | Column84 | Column84 |  |
| 85 | Column85 | Column85 |  |
| 86 | Column86 | Column86 |  |
| 87 | Column87 | Column87 |  |
| 88 | Column88 | Column88 |  |
| 89 | Column89 | Column89 |  |
| 90 | Column90 | Column90 |  |
| 91 | Column91 | Column91 |  |
| 92 | Column92 | Column92 |  |
| 93 | Column93 | Column93 |  |
| 94 | Column94 | Column94 |  |
| 95 | Column95 | Column95 |  |
| 96 | Column96 | Column96 |  |
| 97 | Column97 | Column97 |  |
| 98 | Column98 | Column98 |  |
| 99 | Column99 | Column99 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 0 | Column0 | Column0 |  |
| 1 | 추출구분 | Column1 |  |
| 1 | Column1 | Column1 |  |
| 2 | 파일명 | Column2 |  |
| 2 | Column2 | Column2 |  |
| 3 | 시트명 | Column3 |  |
| 3 | Column3 | Column3 |  |
| 4 | 테이블명 | Column4 |  |
| 4 | Column4 | Column4 |  |
| 5 | 작업년월 | Column5 |  |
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
| 26 | Column26 | Column26 |  |
| 27 | Column27 | Column27 |  |
| 28 | Column28 | Column28 |  |
| 29 | Column29 | Column29 |  |
| 30 | Column30 | Column30 |  |
| 31 | Column31 | Column31 |  |
| 32 | Column32 | Column32 |  |
| 33 | Column33 | Column33 |  |
| 34 | Column34 | Column34 |  |
| 35 | Column35 | Column35 |  |
| 36 | Column36 | Column36 |  |
| 37 | Column37 | Column37 |  |
| 38 | Column38 | Column38 |  |
| 39 | Column39 | Column39 |  |
| 40 | Column40 | Column40 |  |
| 41 | Column41 | Column41 |  |
| 42 | Column42 | Column42 |  |
| 43 | Column43 | Column43 |  |
| 44 | Column44 | Column44 |  |
| 45 | Column45 | Column45 |  |
| 46 | Column46 | Column46 |  |
| 47 | Column47 | Column47 |  |
| 48 | Column48 | Column48 |  |
| 49 | Column49 | Column49 |  |
| 50 | Column50 | Column50 |  |
| 51 | Column51 | Column51 |  |
| 52 | Column52 | Column52 |  |
| 53 | Column53 | Column53 |  |
| 54 | Column54 | Column54 |  |
| 55 | Column55 | Column55 |  |
| 56 | Column56 | Column56 |  |
| 57 | Column57 | Column57 |  |
| 58 | Column58 | Column58 |  |
| 59 | Column59 | Column59 |  |
| 60 | Column60 | Column60 |  |
| 61 | Column61 | Column61 |  |
| 62 | Column62 | Column62 |  |
| 63 | Column63 | Column63 |  |
| 64 | Column64 | Column64 |  |
| 65 | Column65 | Column65 |  |
| 66 | Column66 | Column66 |  |
| 67 | Column67 | Column67 |  |
| 68 | Column68 | Column68 |  |
| 69 | Column69 | Column69 |  |
| 70 | Column70 | Column70 |  |
| 71 | Column71 | Column71 |  |
| 72 | Column72 | Column72 |  |
| 73 | Column73 | Column73 |  |
| 74 | Column74 | Column74 |  |
| 75 | Column75 | Column75 |  |
| 76 | Column76 | Column76 |  |
| 77 | Column77 | Column77 |  |
| 78 | Column78 | Column78 |  |
| 79 | Column79 | Column79 |  |
| 80 | Column80 | Column80 |  |
| 81 | Column81 | Column81 |  |
| 82 | Column82 | Column82 |  |
| 83 | Column83 | Column83 |  |
| 84 | Column84 | Column84 |  |
| 85 | Column85 | Column85 |  |
| 86 | Column86 | Column86 |  |
| 87 | Column87 | Column87 |  |
| 88 | Column88 | Column88 |  |
| 89 | Column89 | Column89 |  |
| 90 | Column90 | Column90 |  |
| 91 | Column91 | Column91 |  |
| 92 | Column92 | Column92 |  |
| 93 | Column93 | Column93 |  |
| 94 | Column94 | Column94 |  |
| 95 | Column95 | Column95 |  |
| 96 | Column96 | Column96 |  |
| 97 | Column97 | Column97 |  |
| 98 | Column98 | Column98 |  |
| 99 | Column99 | Column99 |  |
|  | 정산항목 | 정산항목 |  |

### Buttons (32)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_07`: **행삭제** → `btn_07_onclick`
- `btn_10`: ** 1.파일 불러오기** → `div_search_Button00_onclick`
- `btn_12`: **프로시져생성** → `div_search00_btn_12_onclick`
- `btn_05`: **행삭제** → `div_search00_btn_05_onclick`
- `btn_15`: **3. 패턴 추출(일괄)** → `div_search00_btn_15_onclick`
- `btn_03`: **행삭제** → `btn_03_onclick`
- `btn_02`: **행추가** → `btn_02_onclick`
- `btn_11`: **저장** → `div_search00_Div00_btn_11_onclick`
- `btn_13`: **저장** → `div_search00_Div00_btn_13_onclick`
- `btn_rowdel`: **행삭제** → `div_RtnList_btn_rowdel_onclick`
- `btn_17`: **항목(컬럼)추가** → `div_RtnList_Tab00_tabpage1_Button00_onclick`
- `btn_18`: **항목(컬럼)삭제** → `div_RtnList_Tab00_tabpage1_Button01_onclick`
- `btn_11`: **3.업로드 저장** → `fn_RawUpload`
- `btn_coldel`: **열삭제** → `div_RtnList_btn_coldel_onclick`
- `btn_01`: **결과 조회** → `fnc_getRST`
- `btn_02`: ** 증번매칭처리** → `div_RtnList_Button02_onclick`
- `btn_14`: **저장** → `fn_saveResults`
- `btn_08`: **행삭제** → `div_RtnList_btn_rowdel_onclick`
- `btn_03`: **전체삭제** → `fn_deleteTbl`
- _... and 7 more_

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (4)

- **[business]** `` → 출력
- **[business]** `!fv_chkExcelNewColumn` → dddd
- **[business]** `ds_RAW_data.rowcount == 0` → 엑셀파일을 먼저 불러오세요.
- **[business]** `ds_pattern.rowcount == 0` → 등록된 추출 패턴이 없습니다!
