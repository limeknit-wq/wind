# Contract\CarContractUpload.xfdl

## API Calls (15)

**1. line 196** — callback: `fn_afterSearch`
- args: `fv_schArg`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_list"

**2. line 214** — callback: `fn_afterSearch`
- args: `fv_schArg`
- inDatasets: ds_input=ds_input
- outDatasets: ds_uploadLog=ds_list

**3. line 262** — callback: `fn_afterUploadSave`
- args: `commArg`
- inDatasets: ds_input="

**4. line 581** — callback: `fn_afterSearchPattern`
- args: `"업로드구분="	+ uGubun
		  + " 계약구분="	+ "자동차"
		  + " 보험사코드="	+ insureCD
		  + " 상세구분="	+ dGubun`
- outDatasets: ds_pattern=ds_patternList

**5. line 608** — callback: `fn_afterSearchOutputPattern`
- args: `"업로드구분="	+ uGubun
		  + " 보험사명="	+ insureNM
		  + " 상세구분="	+ dGubun`
- outDatasets: ds_basicCode=ds_list

**6. line 830** — callback: `fn_afterConDelete`
- args: `fv_arg`
- inDatasets: ds_input=

**7. line 914** — callback: `fn_afterConSave`
- args: `fv_arg`
- inDatasets: "ds_input="

**8. line 937** — callback: `fn_afterConApply`
- args: `fv_arg`
- inDatasets: "ds_input="

**9. line 973** — callback: `fn_afterPatternSave`
- args: `commArg`
- inDatasets: ds_input=ds_pattern:U

**10. line 1183** — callback: `fn_afterSearchDetail`
- args: `fv_arg`
- inDatasets: ds_input=
- outDatasets: ds_carListDetail=ds_list

**11. line 1522** — callback: `fn_afterMatchUdate`
- args: `fv_arg`

**12. line 1567** — callback: `fn_afterApply`
- args: `fv_arg`
- inDatasets: ds_input=ds_input

**13. line 1681** — callback: `fn_afterBatch`
- args: `"업적년월="+sDate+	
			 " 보험사코드="+sInsu`
- inDatasets: =ds_input

**14. line 1727** — callback: `fn_afterBatch`
- args: `"업적년월="+sDate+	
			 " 보험사코드="+sInsu`
- inDatasets: =ds_input

**15. line 1756** — callback: `fn_afterCalc`
- args: `"업적년월="+sDate+	
			 " 보험사코드="+sInsu`
- inDatasets: =ds_input

## DTOs (Datasets)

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

### `ds_carKeepList` (58 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 영수일자 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 모집사용인코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 보종 | STRING | 256 |
| 물건구분 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 책임보험료 | STRING | 256 |
| 임의보험료 | STRING | 256 |
| 보험개시일자 | STRING | 256 |
| 보험종기일자 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 영수구분 | STRING | 256 |
| 등지구분 | STRING | 256 |
| 차량종류 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 차량용도 | STRING | 256 |
| 할인할증율 | STRING | 256 |
| 집중관리계약 | STRING | 256 |
| 결제방법 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 나눔특약 | STRING | 256 |
| 마일리지특약 | STRING | 256 |
| 성과우대 | STRING | 256 |
| 성과지급여부 | STRING | 256 |
| 업무구분 | STRING | 256 |
| 수수료등급 | STRING | 256 |
| 사업용구분 | STRING | 256 |
| 우량구분 | STRING | 256 |
| FP지급율 | STRING | 256 |
| 비례수수료 | STRING | 256 |
| 성과수수료 | STRING | 256 |
| 성과수수료2 | STRING | 256 |
| 수수료합계 | STRING | 256 |
| 책임수수료 | STRING | 256 |
| 임의수수료 | STRING | 256 |
| 수수료공제액 | STRING | 256 |
| 수수료지급액 | STRING | 256 |
| 배서구분 | STRING | 256 |
| 처리구분 | STRING | 256 |
| 처리사유 | STRING | 256 |
| 수수료오류 | STRING | 256 |
| 지사공제액 | STRING | 256 |
| 지사지급수수료 | STRING | 256 |
| 업무구분코드 | STRING | 256 |

### `ds_carListDetail` (28 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 본부명 | STRING | 20 |
| 지사명 | STRING | 20 |
| 지점명 | STRING | 20 |
| 팀명 | STRING | 20 |
| 업적년월 | STRING | 6 |
| 보험사코드 | STRING | 15 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 20 |
| 영수일자 | STRING | 8 |
| 차량번호 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 보험료 | STRING | 20 |
| 비례수수료 | STRING | 20 |
| 비례수수료율 | STRING | 20 |
| 성과수수료 | STRING | 20 |
| 성과수수료율 | STRING | 20 |
| 수령수수료 | STRING | 20 |
| 수령수수료율 | STRING | 20 |
| 보험개시일자 | STRING | 256 |
| 보험종기일자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 물건구분 | STRING | 256 |
| 인수구분 | STRING | 256 |
| 사용인코드 | STRING | 50 |
| 사원코드 | STRING | 50 |
| 사원명 | STRING | 50 |

### `ds_carNewList` (51 cols)

| Column | Type | Size |
|---|---|---|
| 체크 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 영수일자 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 처리일자 | STRING | 256 |
| 보험개시일자 | STRING | 256 |
| 보험종기일자 | STRING | 256 |
| 상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 나눔특약 | STRING | 256 |
| 물건구분 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 피보험자주민번호 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약자주민번호 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 차량종류 | STRING | 256 |
| 보험료 | STRING | 256 |
| 책임보험료 | STRING | 256 |
| 임의보험료 | STRING | 256 |
| 비례수수료 | STRING | 256 |
| 성과수수료 | STRING | 256 |
| 수수료합계 | STRING | 256 |
| 마일리지 | STRING | 256 |
| 배서구분코드 | STRING | 256 |
| 배서구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 세부구분 | STRING | 256 |
| 인수구분 | STRING | 256 |
| 수수료차등 | STRING | 256 |
| 결제방법 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 영수구분 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 전보험사명 | STRING | 256 |
| 할인할증 | STRING | 256 |
| 모집사용인코드 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 배서여부 | STRING | 256 |
| 계속보험료여부 | STRING | 256 |
| 구분 | STRING | 256 |
| 처리구분 | STRING | 256 |
| 처리사유 | STRING | 256 |

### `ds_input` (18 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| CD_DEPT01 | STRING | 256 |
| CD_DEPT02 | STRING | 256 |
| CD_DEPT03 | STRING | 256 |
| CD_DEPT04 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 영수시작일자 | STRING | 256 |
| 영수종료일자 | STRING | 256 |
| 모집인사원코드 | STRING | 256 |
| 모집인사원명 | STRING | 256 |
| 관리인사원코드 | STRING | 256 |
| 관리인사원명 | STRING | 256 |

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

### `ds_pattern` (8 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 업로드구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 상세구분 | STRING | 256 |
| 항목명 | STRING | 256 |
| 위치 | STRING | 256 |
| 엑셀위치 | STRING | 256 |
| 엑셀항목명 | STRING | 256 |

### `ds_procGbn` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_result_txt` (1 cols)

| Column | Type | Size |
|---|---|---|
| 결과 | STRING | 256 |

### `ds_uploadLog` (6 cols)

| Column | Type | Size |
|---|---|---|
| 기준일자 | STRING | 256 |
| 업로드구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 계약반영여부 | STRING | 256 |
| 처리건수 | STRING | 256 |

### `innerdataset` (18 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (92)
- `stc_40`: 15
- `stc_09`: 20
- `stc_00`: 5
- `stc_01`: 5
- `st_STitle00`: 추출 패턴
- `stc_02`: 5
- `stc_00`: 10
- `stc_02`: 5
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_01`: 15
- `sta_ynRetire01`: 업적년월
- `sta_conGubun01`: 보험사
- `stc_03`: 15
- `stc_02`: 15
- `sta_conGubun`: 업로드구분
- `stc_04`: 15
- `stc_05`: 15
- `sta_conGubun00`: 구분
- `stc_06`: 15
- `stc_04`: 10
- `st_STitle00`: 보험사
- `sta_exGridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_05`: 15
- `stc_03`: 15
- `stc_01`: 10
- `st_STitle`: 추출 리스트
- `sta_upGridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_06`: 15
- `stc_00`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_23`: 5
- `sta_recruitFP`: 모집인(FP)
- _... and 52 more_

### Input Controls (17)
- **Edit** (7): edt_zoom, edt_insureNum, edt_recruitFP_cd, edt_recruitFP_nm, edt_carNum, edt_contractName, edt_insuredName
- **Combo** (7): exSheet, cbo_insure, cbo_conGubun, cbo_insure, cbo_conGubun, cbo_insure, cbo_conGubun
- **Radio** (2): rdo_gbn, rdo_match
- **CheckBox** (1): delChk

### Combo/Radio Options
- **exSheet** (Combo): 0=1번째시트 | 1=2번째시트 | 2=3번째시트 | 3=4번째시트 | 4=5번째시트 | 5=6번째시트 | 6=7번째시트 | 7=8번째시트 | 8=9번째시트 | 9=10번째시트
- **cbo_conGubun** (Combo): 신계약=신계약 | 수수료=수수료 | 신계약=신계약 | 수수료=수수료 | 신계약=신계약 | 수수료=수수료
- **rdo_gbn** (Radio): 실적=실적 | 해지=해지
- **rdo_match** (Radio): 전체 | N=매칭 | Y=비매칭 | Z=수수료오류

### UI ↔ Dataset Bindings (7)
- `Tab00.tabpage2.div_search.edt_insuredName.value` ↔ `ds_input.피보험자`
- `Tab00.tabpage2.div_search.edt_contractName.value` ↔ `ds_input.계약자`
- `Tab00.tabpage2.div_search.cbo_insure.value` ↔ `ds_input.보험사코드`
- `Tab00.tabpage2.div_search.edt_carNum.value` ↔ `ds_input.차량번호`
- `Tab00.tabpage2.div_search.edt_insureNum.value` ↔ `ds_input.증권번호`
- `Tab00.tabpage2.div_search.edt_recruitFP_cd.value` ↔ `ds_input.모집인사원코드`
- `Tab00.tabpage2.div_search.edt_recruitFP_nm.value` ↔ `ds_input.모집인사원명`

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 추출위치 | 위치 |  |
| 2 | 엑셀위치 | 엑셀위치 |  |
| 3 | 엑셀항목명 | 엑셀항목명 |  |
|  | 추출항목명 | 결과 |  |
|  | 업로드 처리 결과 | 결과 |  |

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
|  | Column0 | Column0 |  |

**`exGrid00` (format=`default`)**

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

**`grd_conCarNewList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO |  |  |
| 2 | 업적년월 | 업적년월 | yyyy-MM |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 영수일자 | 영수일자 |  |
| 6 | 본부명 | 본부명 |  |
| 7 | 지사명 | 지사명 |  |
| 8 | 지점명 | 지점명 |  |
| 9 | 팀명 | 팀명 |  |
| 10 | 모집인
 FP코드 | 모집사용인코드 |  |
| 11 | 모집인
 사원코드 | 모집사원코드 |  |
| 12 | 모집인
 사원명 | 모집사원명 |  |
| 13 | 처리일자 | 처리일자 |  |
| 14 | 보험시기 | 보험개시일자 |  |
| 15 | 보험종기 | 보험종기일자 |  |
| 16 | 상품코드 | 상품코드 |  |
| 17 | 상품명 | 상품명 |  |
| 18 | 나눔특약 | 나눔특약 |  |
| 19 | 물건구분 | 물건구분 |  |
| 20 | 피보험자명 | 피보험자 |  |
| 21 | 피보험자주민번호 | 피보험자주민번호 |  |
| 22 | 계약자명 | 계약자 |  |
| 23 | 계약자주민번호 | 계약자주민번호 |  |
| 24 | 차량번호 | 차량번호 |  |
| 25 | 차량종류 | 차량종류 |  |
| 26 | 보험료 | 보험료 |  |
| 27 | 책임보험료 | 책임보험료 |  |
| 28 | 임의보험료 | 임의보험료 |  |
| 29 | 비례수수료 | 비례수수료 |  |
| 30 | 성과수수료 | 성과수수료 |  |
| 31 | 수수료합계 | 수수료합계 |  |
| 32 | 마일리지 | 마일리지 |  |
| 33 | 배서구분코드 | 배서구분코드 |  |
| 34 | 배서구분 | 배서구분 |  |
| 35 | 계약구분 | 계약구분 |  |
| 36 | 세부구분 | 세부구분 |  |
| 37 | 인수구분 | 인수구분 |  |
| 38 | 수수료차등 | 수수료차등 |  |
| 39 | 결제방법 | 결제방법 |  |
| 40 | 납입방법 | 납입방법 |  |
| 41 | 영수구분 | 영수구분 |  |
| 42 | 납입회차 | 납입회차 |  |
| 43 | 전보험사명 | 전보험사명 |  |
| 44 | 할인할증 | 할인할증 | 0.000 |
| 45 | 배서여부 | 배서여부 |  |
| 46 | 계속보험료
 여부 | 계속보험료여부 |  |
| 47 | 실적해지
 구분 | 구분 |  |
| 48 | 처리구분 | 처리구분 |  |
| 49 | 처리사유 | 처리사유 |  |
|  |  | 체크 |  |

**`grd_conCarKeepList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | NO |  |  |
| 2 | 업적년월 | 업적년월 | yyyy-MM |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 영수일자 | 영수일자 |  |
| 6 | 본부명 | 본부명 |  |
| 7 | 지사명 | 지사명 |  |
| 8 | 지점명 | 지점명 |  |
| 9 | 팀명 | 팀명 |  |
| 10 | 모집인
 FP코드 | 모집사용인코드 |  |
| 11 | 모집인
 사원코드 | 모집사원코드 |  |
| 12 | 모집인
 사원명 | 모집사원명 |  |
| 13 | 상품코드 | 상품코드 |  |
| 14 | 보종 | 보종 |  |
| 15 | 물건구분 | 물건구분 |  |
| 16 | 피보험자명 | 피보험자 |  |
| 17 | 계약자명 | 계약자 |  |
| 18 | 보험료 | 보험료 |  |
| 19 | 책임보험료 | 책임보험료 |  |
| 20 | 임의보험료 | 임의보험료 |  |
| 21 | 보험시기 | 보험개시일자 |  |
| 22 | 보험종기 | 보험종기일자 |  |
| 23 | 납입회차 | 납입회차 |  |
| 24 | 영수구분 | 영수구분 |  |
| 25 | 등지구분 | 등지구분 |  |
| 26 | 차량종류 | 차량종류 |  |
| 27 | 차량번호 | 차량번호 |  |
| 28 | 차량용도 | 차량용도 |  |
| 29 | 할인할증율 | 할인할증율 | 0.0 |
| 30 | 집중관리계약 | 집중관리계약 |  |
| 31 | 결제방법 | 결제방법 |  |
| 32 | 납입방법 | 납입방법 |  |
| 33 | 나눔특약 | 나눔특약 |  |
| 34 | 마일리지특약 | 마일리지특약 |  |
| 35 | 성과우대 | 성과우대 |  |
| 36 | 성과지급여부 | 성과지급여부 |  |
| 37 | 수수료등급 | 수수료등급 |  |
| 38 | 사업용구분 | 사업용구분 |  |
| 39 | 우량구분 | 우량구분 |  |
| 40 | 비례수수료 | 비례수수료 |  |
| 41 | 성과1 | 성과수수료 |  |
| 42 | 성과2 | 성과수수료2 |  |
| 43 | 수수료합계 | 수수료합계 |  |
| 44 | 업무구분 | 업무구분코드 |  |
| 45 | 지사공제 | 지사공제액 |  |
| 46 | 지사지급수수료 | 지사지급수수료 |  |
| 47 | 배서구분 | 배서구분 |  |
| 48 | 처리구분 | 처리구분 |  |
| 49 | 처리사유 | 처리사유 |  |
| 50 | 수수료오류 | 수수료오류 |  |
|  |  | 체크 |  |

**`grd_conLogList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 보험사명 |  |
| 2 | 처리구분 | 계약반영여부 |  |
| 3 | 처리건수 | 처리건수 |  |
|  | 업적년월 | 기준일자 | yyyy-MM |

### Buttons (25)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_loadFile`: ** 파일 불러오기** → `Tab00_tabpage1_div_search00_btn_loadFile_onclick`
- `btn_saveDB`: **업로드 저장** → `Tab00_tabpage1_div_search00_btn_saveDB_onclick`
- `btn_exprt_pattern1`: **패턴 추출(건별)** → `Tab00_tabpage1_div_search00_btn_13_onclick`
- `btn_exprt_pattern2`: **패턴 추출(일괄)** → `Tab00_tabpage1_div_search00_btn_00_onclick`
- `btn_delPatternList`: **행삭제** → `Tab00_tabpage1_div_search00_btn_delPatternList_onclick`
- `btn_savePattern`: ** 패턴 저장** → `Tab00_tabpage1_div_search00_btn_savePattern_onclick`
- `btn_resetClick`: **선택 초기화** → `Tab00_tabpage1_btn_resetClick_onclick`
- `btn_delExcelList`: **행삭제** → `Tab00_tabpage1_btn_delExcelList_onclick`
- `btn_delCol`: **선택 컬럼 삭제** → `Tab00_tabpage1_btn_delCol_onclick`
- `btn_selectReset`: **선택 초기화** → `Tab00_tabpage1_btn_selectReset_onclick`
- `btn_delOutList`: **행삭제** → `Tab00_tabpage1_btn_delOutList_onclick`
- `btn_zoom`: **크게보기** → `Tab00_tabpage1_btn_zoom_onclick`
- `btn_initRecruitFP`: **..** → `Tab00_tabpage2_div_search_btn_initRecruitFP_onclick`
- `btn_delList`: **체크삭제** → `Tab00_tabpage2_btn_delList_onclick`
- `btn_saveDB`: **계약 최종반영** → `Tab00_tabpage2_btn_saveDB_onclick`
- `btn_matchProc`: **사원 매칭 처리** → `Tab00_tabpage2_btn_matchProc_onclick`
- `Button00`: ** 1.성과수수료집계** → `Tab00_tabpage2_Button00_onclick`
- `Button01`: **2.FP용산출생성** → `Tab00_tabpage2_Button01_onclick`
- `Button02`: **3.정산자료생성** → `Tab00_tabpage2_Button02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
