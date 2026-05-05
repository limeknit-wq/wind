# Pay\ContractInsaExcptF.xfdl

## API Calls (8)

**1. line 177** — callback: `fv_afterSearch`
- args: `"업적년월="		+ nDate			
		  + " 점포코드="		+ nDeptCD`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_output"

**2. line 222** — callback: `fv_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 263** — callback: `fv_afterSave`
- args: `"업적년월i="+nData`
- inDatasets: ds_input=ds_list2:U

**4. line 286** — callback: `fv_afterDelete`
- args: `fv_arg`
- inDatasets: ds_input=

**5. line 741** — callback: `fv_afterSave`
- args: `commArg
		  + " 업적년월i="	+ nData`
- inDatasets: "ds_input="

**6. line 1066** — callback: `fn_afterProc`
- args: `commArg
			  + " 업적년월i="	+ nData`
- inDatasets: ds_input=ds_input

**7. line 1120** — callback: `fn_afterDelete2`
- args: `"SEQ=" + nSeq
				+ " " + commArg`
- inDatasets: ds_input=

**8. line 1219** — callback: `fv_afterSearch`
- inDatasets: ds_input=ds_input2
- outDatasets: "=ds_output"

## DTOs (Datasets)

### `ds_excel_format` (5 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 50 |
| 사원코드 | STRING | 20 |
| 사원명 | STRING | 50 |
| 보험사명 | STRING | 100 |
| 사용인코드 | STRING | 50 |

### `ds_excel_insure` (1 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |

### `ds_input` (14 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 3 |
| 작업구분 | STRING | 5 |
| 마감일자 | STRING | 8 |
| 사업단코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 지점코드 | STRING | 10 |
| 센터코드 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 증권번호 | STRING | 50 |
| 정합성여부 | STRING | 1 |
| 작업완료여부 | STRING | 1 |
| 시작업적년월 | STRING | 1 |
| 종료업적년월 | STRING | 1 |

### `ds_input2` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 3 |
| 작업구분 | STRING | 10 |
| 변경시작일자 | STRING | 10 |
| 변경종료일자 | STRING | 10 |
| 변경사원코드 | STRING | 10 |
| 시작업적년월 | STRING | 10 |
| 종료업적년월 | STRING | 10 |

### `ds_inputSawon` (8 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |

### `ds_list` (25 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 100 |
| 증권번호 | STRING | 50 |
| 사원코드 | STRING | 20 |
| 사원명 | STRING | 100 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 256 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 256 |
| 수금사원 | STRING | 20 |
| 상품구분 | STRING | 50 |
| 상품명 | STRING | 200 |
| 계약일자 | STRING | 256 |
| 계약자명 | STRING | 50 |
| 납입방법 | STRING | 20 |
| 보험료 | FLOAT | 10 |
| 환산보험료 | FLOAT | 10 |
| 수수료총액 | FLOAT | 10 |
| 원장모집사용인 | STRING | 256 |
| 원장수금사용인 | STRING | 256 |

### `ds_list2` (33 cols)

| Column | Type | Size |
|---|---|---|
| chk | STRING | 1 |
| 업적년월 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 100 |
| 증권번호 | STRING | 50 |
| 사원코드 | STRING | 20 |
| 사원명 | STRING | 100 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 100 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 100 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 100 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 100 |
| 사용인코드 | STRING | 50 |
| SEQ | STRING | 20 |
| 계약자 | STRING | 100 |
| 환산성적 | BIGDECIMAL | 10 |
| 상품코드 | STRING | 30 |
| 상품종류 | STRING | 100 |
| 상품명 | STRING | 256 |
| 계약일자 | STRING | 10 |
| 납입주기 | STRING | 20 |
| 납입기간 | STRING | 20 |
| 계약이관구분명 | STRING | 30 |
| 신규일자 | STRING | 20 |
| 변경일자 | STRING | 20 |
| 변경소속 | STRING | 100 |
| 변경자코드 | STRING | 20 |
| 변경자성명 | STRING | 50 |
| 보험료 | STRING | 20 |
| 변경전소속 | STRING | 256 |

### `ds_list3` (5 cols)

| Column | Type | Size |
|---|---|---|
| 증권번호 | STRING | 50 |
| 사원코드 | STRING | 20 |
| 사원명 | STRING | 50 |
| 보험사명 | STRING | 100 |
| 사용인코드 | STRING | 50 |

### `ds_list3_1` (23 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 100 |
| 증권번호 | STRING | 50 |
| 사원코드 | STRING | 20 |
| 사원명 | STRING | 100 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 100 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 100 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 100 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 100 |
| 정합성여부 | STRING | 1 |
| 작업완료여부 | STRING | 10 |
| 작업자 | STRING | 10 |
| 작업자명 | STRING | 30 |
| 작업일자 | STRING | 30 |
| 등록자 | STRING | 10 |
| 등록자명 | STRING | 30 |
| 등록일자 | STRING | 30 |
| 사용인코드 | STRING | 50 |

### `ds_result_txt` (1 cols)

| Column | Type | Size |
|---|---|---|
| 결과 | STRING | 256 |

### `innerdataset` (8 cols)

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

## UI Components

### Labels (62)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_02`: 15
- `sta_collectSw`: 사원
- `stc_03`: 15
- `sta_insure`: 보험사
- `stc_10`: 15
- `stc_06`: 5
- `stc_07`: 15
- `sta_insureNum`: 증권번호
- `stc_08`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_40`: 10
- `stc_40`: 10
- `st_STitle`: 매칭오류계약 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_payTerm`: 사업단
- `stc_conTerm`: 본부
- `stc_payKind`: 지점
- `stc_conSDate`: * 사원
- `stc_payTerm00`: 업적년월
- `stc_conTerm00`: * 증권번호
- `stc_payTerm01`: * 보험사
- `stc_01`: 10
- `stc_40`: 10
- `st_STitle`: 증권번호관리 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_payTerm00`: * 변경기간
- `stc_payTerm`: 사업단
- `stc_conTerm`: 본부
- `stc_payKind`: 지점
- `stc_conSDate`: * 변경사원
- `stc_payTerm01`: 마감월도
- _... and 22 more_

### Input Controls (20)
- **Edit** (15): edt_collectSw_cd, edt_collectSw_nm, edt_insureNum, edt_bonsa, edt_jisa, edt_jijum, edt_chgSw_cd, edt_chgSw_nm, edt_jisa00, edt_bonsa00, edt_bonsa, edt_jisa, edt_jijum, edt_chgSw_cd, edt_chgSw_nm
- **Combo** (3): cbo_insure, cbo_matchYN, cbo_workYN
- **Radio** (1): Radio00
- **Calendar** (1): cal_yymm

### Combo/Radio Options
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용
- **cbo_matchYN** (Combo): A=- 전체 - | Y=사원코드 정확 | N=사원코드 불명
- **cbo_workYN** (Combo): A=- 전체 - | Y=완료 | N=미실행
- **Radio00** (Radio): L=생보 | N=손보

### UI ↔ Dataset Bindings (13)
- `Tab00.tabpage1.Div00.edt_bonsa.value` ↔ `ds_list.본부명`
- `Tab00.tabpage1.Div00.edt_jisa.value` ↔ `ds_list.지사명`
- `Tab00.tabpage1.Div00.edt_jijum.value` ↔ `ds_list.지점명`
- `Tab00.tabpage1.Div00.edt_chgSw_cd.value` ↔ `ds_list.사원코드`
- `Tab00.tabpage1.Div00.edt_chgSw_nm.value` ↔ `ds_list.사원명`
- `Tab00.tabpage1.Div00.edt_jisa00.value` ↔ `ds_list.증권번호`
- `Tab00.tabpage1.Div00.edt_bonsa00.value` ↔ `ds_list.보험사명`
- `Tab00.tabpage1.Div00.cal_yymm.value` ↔ `ds_list.업적년월`
- `Tab00.tabpage2.Div00.edt_bonsa.value` ↔ `ds_inputSawon.본부명`
- `Tab00.tabpage2.Div00.edt_jisa.value` ↔ `ds_inputSawon.지사명`
- `Tab00.tabpage2.Div00.edt_jijum.value` ↔ `ds_inputSawon.지점명`
- `Tab00.tabpage2.Div00.edt_chgSw_cd.value` ↔ `ds_inputSawon.사원코드`
- `Tab00.tabpage2.Div00.edt_chgSw_nm.value` ↔ `ds_inputSawon.사원명`

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 사용인코드 | 사용인코드 |  |
|  | 증권번호 | 증권번호 |  |

**`grd_insure` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 보험사명 | NM_CODE |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | 사원코드 |  |
| 1 | 보험사코드 | 사원코드 |  |
| 1 | 사원코드 | 사원코드 |  |
| 2 | 증권번호 | 사원명 |  |
| 2 | 보험사명 | 사원명 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 사원코드 | 보험사명 |  |
| 3 | 마감월도 | 보험사명 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 사원명 | 사용인코드 |  |
| 4 | 증권번호 | 사용인코드 |  |
| 4 | 사용인코드 | 사용인코드 |  |
| 5 | 사업단명 | 사원코드 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 본부명 | 사원명 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 계약자 | 사용인코드 |  |
| 7 | 사용인코드 | 사용인코드 |  |
| 8 | 상품명 | 상품코드 |  |
| 8 | 상품코드 | 상품코드 |  |
| 9 | 계약일자 | 상품종류 |  |
| 9 | 상품종류코드 | 상품종류 |  |
| 10 | 납입방법 | 상품명 |  |
| 10 | 상품명 | 상품명 |  |
| 11 | 보험료 | 계약일자 |  |
| 11 | 계약일자 | 계약일자 |  |
| 12 | 수수료총액 | 납입주기 |  |
| 12 | 납입주기 | 납입주기 |  |
| 13 | 원장모집사용인 | 납입기간 |  |
| 13 | 납입기간 | 납입기간 |  |
| 14 | 원장수금사용인 | 보험료 |  |
| 14 | 보험료 | 보험료 |  |
| 15 | 환산성적 | 환산성적 |  |
| 16 | 이관여부 | 계약이관구분명 |  |
| 17 | 사업단코드 | 본부코드 |  |
| 18 | 사업단명 | 본부명 |  |
| 19 | 본부코드 | 지사코드 |  |
| 20 | 본부명 | 지사명 |  |
| 21 | 지점코드 | 지점코드 |  |
| 22 | 지점명 | 지점명 |  |
| 23 | 계약자 | 계약자 |  |
| 24 | 신규일자 | 신규일자 |  |
| 25 | 변경일자 | 변경일자 |  |
| 26 | 변경전사업단 | 변경전소속 |  |
| 27 | 변경자소속 | 변경소속 |  |
| 28 | 변경자코드 | 변경자코드 |  |
| 29 | 변경자성명 | 변경자성명 |  |
|  | 업적년월 | 증권번호 |  |
|  |  | 증권번호 |  |
|  | 증권번호 | 증권번호 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 증권번호 | 증권번호 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 사용인코드 | 사용인코드 |  |
| 5 | 사업단명 | 본부명 |  |
| 6 | 본부명 | 지사명 |  |
| 7 | 지점명 | 지점명 |  |
| 8 | 정합성 | 정합성여부 |  |
| 9 | 작업완료여부 | 작업완료여부 |  |
| 10 | 등록자 사업단명 | 등록자사업단명 |  |
| 11 | 등록자 | 등록자명 |  |
| 12 | 처리일자 | 처리일자 |  |
| 13 | 증번 오류여부 | 증번오류여부 |  |
|  | 보험사명 | 보험사명 |  |

**`grd_Proc` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 업로드 처리 결과 | 결과 |  |

### Buttons (17)
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initCollectSw`: **..** → `Tab00_tabpage1_Div00_btn_initCollectSw_onclick`
- `btn_proc`: **변경건 조회** → `Tab00_tabpage2_Div00_btn_proc_onclick`
- `btn_initCollectSw`: **..** → `Tab00_tabpage2_Div00_btn_initCollectSw_onclick`
- `btn_del`: **삭제** → `Tab00_tabpage2_btn_del_onclick`
- `btn_tpg2CSV`: **CSV** → `Tab00_tabpage2_btn_tpg2CSV_onclick`
- `btn_tpg2CSV2`: **CSV 2** → `Tab00_tabpage2_btn_tpg2CSV2_onclick`
- `btn_ExcelUP`: **엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_ExcelDown`: **내역 다운로드** → `Tab00_tabpage3_btn_ExcelDown_onclick`
- `btn_proc`: **인사예외처리 DB 반영** → `div_search_btn_proc_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[business]** `ds_list.rowposition == -1` → 리스트에서 사원을 선택하세요.
- **[business]** `ds_list3.rowcount <> 0` → 엑셀일괄업로드 자료가 있습니다. 저장 후 인사예외처리 DB 반영하세요.
- **[range]** `ds_list2.findRow("chk",1) < 0` → 리스트에서 체크된 사원이 없습니다.
