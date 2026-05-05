# Account\AccSijaeMag.xfdl

## API Calls (9)

**1. line 139** — callback: `fn_afterSearch`
- args: `sArg`
- inDatasets: ds_input=ds_input

**2. line 188** — callback: `fn_afterSearch`
- args: `sArg`
- inDatasets: ds_input=ds_input2

**3. line 206** — callback: `fn_afterMagam`
- args: `"구분=k 시재구분=통장 마감년월=" + nYYMM +" 점포코드="+	deptCode`
- outDatasets: ds_deptMagam=ds_output1

**4. line 360** — callback: `fn_afterSearch`
- args: `cdProgramGbn="
		  + " nmProgram="
		  + " url="
		  + " ynUse=1`
- outDatasets: ds_list3_tree=ds_output

**5. line 379** — callback: `fn_afterSearch`
- args: `"메뉴코드="+cd_program`
- outDatasets: ds_list3=ds_output3

**6. line 750** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_tab1_list:U

**7. line 877** — callback: `fn_afterSave2`
- args: `"작업사원="+gv_EmpCode+" 시재구분=통장 마감년월="+nYYMM+" 점포코드="+sBonbuCode`
- inDatasets: ds_input=ds_deptMagam:U

**8. line 961** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_input_del:U

**9. line 1202** — callback: `fn_afterSaveFile`
- inDatasets: ds_input=ds_file_data:U

## DTOs (Datasets)

### `ds_Bonbu` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_deptMagam` (4 cols)

| Column | Type | Size |
|---|---|---|
| 사업단마감메시지 | STRING | 256 |
| 본사마감메시지 | STRING | 256 |
| 점포마감 | STRING | 256 |
| 본사마감 | STRING | 256 |

### `ds_excel_cause1` (2 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |
| CD_CODE | STRING | 256 |

### `ds_excel_cause2` (2 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |
| CD_CODE | STRING | 256 |

### `ds_file_data` (3 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 256 |
| 파일명 | STRING | 100 |
| 파일URL | STRING | 300 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시재년월 | STRING | 10 |
| 본부코드 | STRING | 20 |
| 계좌번호 | STRING | 30 |

### `ds_input2` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 10 |
| 시작년월 | STRING | 10 |
| 종료년월 | STRING | 10 |
| 계좌번호 | STRING | 50 |

### `ds_input_del` (3 cols)

| Column | Type | Size |
|---|---|---|
| 본부코드 | STRING | 10 |
| 시재년월 | STRING | 10 |
| 구분 | STRING | 10 |

### `ds_static` (4 cols)

| Column | Type | Size |
|---|---|---|
| 시재년월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 업로드일자 | STRING | 256 |
| 업로드건수 | STRING | 256 |

### `ds_tab1_excel` (17 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 시재년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 통장코드 | STRING | 256 |
| 계정과목 | STRING | 256 |
| 거래일자 | STRING | 256 |
| 출금액 | STRING | 256 |
| 입금액 | STRING | 256 |
| 잔액 | STRING | 256 |
| 의뢰인 | STRING | 256 |
| 상대계좌번호 | STRING | 256 |
| 상대은행 | STRING | 256 |
| 거래구분 | STRING | 256 |
| 내용 | STRING | 256 |
| 증빙 | STRING | 256 |
| 거래처명 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

### `ds_tab1_list` (20 cols)

| Column | Type | Size |
|---|---|---|
| 시재년월 | STRING | 256 |
| 통장코드 | STRING | 256 |
| 계정과목 | STRING | 256 |
| 거래일시 | STRING | 256 |
| 출금액 | STRING | 256 |
| 입금액 | STRING | 256 |
| 잔액 | STRING | 256 |
| 의뢰인 | STRING | 256 |
| 상대계좌번호 | STRING | 256 |
| 상대은행 | STRING | 256 |
| 거래구분 | STRING | 256 |
| 내용 | STRING | 256 |
| 증빙 | STRING | 256 |
| 거래처명 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 일련번호 | BIGDECIMAL | 256 |
| 본부명 | STRING | 256 |
| 파일명 | STRING | 256 |
| 파일URL | STRING | 300 |

### `ds_tab1_list00` (17 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 시재년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 통장코드 | STRING | 256 |
| 계정과목 | STRING | 256 |
| 거래일자 | STRING | 256 |
| 출금액 | STRING | 256 |
| 입금액 | STRING | 256 |
| 잔액 | STRING | 256 |
| 의뢰인 | STRING | 256 |
| 상대계좌번호 | STRING | 256 |
| 상대은행 | STRING | 256 |
| 거래구분 | STRING | 256 |
| 내용 | STRING | 256 |
| 증빙 | STRING | 256 |
| 거래처명 | STRING | 256 |
| 등록사원코드 | STRING | 256 |

### `ds_yn` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

## UI Components

### Labels (41)
- `stc_00`: 3
- `stc_40`: 15
- `stc_09`: 20
- `stc_04`: 10
- `stc_05`: 15
- `sta_dept01`: 사업단
- `stc_11`: 20
- `stc_15`: 5
- `stc_12`: 10
- `stc_13`: 15
- `stc_02`: 15
- `sta_FPCode00`: 시재년월
- `stc_01`: 15
- `stc_03`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static00`: * 계정과목과 증빙(선택) 자료를 정확하게 맞춰서 등록하세요
- `Static01`: 업로드 기준년월
- `Static00`: 사업단 :
- `Static01`: 마감년월 :
- `Static02`: Static02
- `Static03`: Static03
- `Static04`: 사업단마감 :
- `Static05`: 마감여부(사업단)
- `Static06`: 본사마감 :
- `Static07`: 마감여부(본사)
- `Static02`: 계정과목(필터)
- `Static03`: 증빙(필터)
- `stc_16`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static00`: * 사업단별, 시재자료 업로드 통계입니다
- `stc_09`: 20
- `stc_04`: 10
- `sta_FPCode`: 구간조회(거래일자)
- `stc_05`: 15
- `stc_11`: 20
- `stc_15`: 5
- `stc_12`: 10
- `sta_schDate`: 계좌번호(통장코드)
- `stc_02`: 15
- `stc_00`: 15
- _... and 1 more_

### Input Controls (7)
- **Edit** (1): edt_useNm
- **Combo** (6): cb_Jisa, cb_Jijum, cb_Team, Combo00, Combo00, Combo01

### UI ↔ Dataset Bindings (63)
- `div_search.cb_Team.value` ↔ `ds_gds_UserInfo.팀코드`
- `div_search.cb_Jijum.value` ↔ `ds_input.지점코드`
- `edt_cdProgram.value` ↔ `ds_list.CD_PROGRAM`
- `cbo_cdParent.value` ↔ `ds_list.CD_PARENT`
- `cbo_cdProgramGbn.value` ↔ `ds_list.CD_PROGRAMGBN`
- `edt_nmProgram.value` ↔ `ds_list.NM_PROGRAM`
- `edt_noLevel.value` ↔ `ds_list.NO_LEVEL`
- `edt_url.value` ↔ `ds_list.URL`
- `chk_ynUse.value` ↔ `ds_list.YN_USE`
- `edt_btn01Nm.value` ↔ `ds_list.BTN_NAM_01`
- `chk_btnYn01.value` ↔ `ds_list.BTN_YN_01`
- `edt_btn02Nm.value` ↔ `ds_list.BTN_NAM_02`
- `chk_btnYn02.value` ↔ `ds_list.BTN_YN_02`
- `edt_btn03Nm.value` ↔ `ds_list.BTN_NAM_03`
- `chk_btnYn03.value` ↔ `ds_list.BTN_YN_03`
- `edt_btn04Nm.value` ↔ `ds_list.BTN_NAM_04`
- `chk_btnYn04.value` ↔ `ds_list.BTN_YN_04`
- `edt_btn05Nm.value` ↔ `ds_list.BTN_NAM_05`
- `chk_btnYn05.value` ↔ `ds_list.BTN_YN_05`
- `edt_btn06Nm.value` ↔ `ds_list.BTN_NAM_06`
- `chk_btnYn06.value` ↔ `ds_list.BTN_YN_06`
- `edt_btn07Nm.value` ↔ `ds_list.BTN_NAM_07`
- `chk_btnYn07.value` ↔ `ds_list.BTN_YN_07`
- `edt_btn08Nm.value` ↔ `ds_list.BTN_NAM_08`
- `chk_btnYn08.value` ↔ `ds_list.BTN_YN_08`
- `edt_btn09Nm.value` ↔ `ds_list.BTN_NAM_09`
- `chk_btnYn09.value` ↔ `ds_list.BTN_YN_09`
- `edt_btn10Nm.value` ↔ `ds_list.BTN_NAM_10`
- `chk_btnYn10.value` ↔ `ds_list.BTN_YN_10`
- `edt_btn11Nm.value` ↔ `ds_list.BTN_NAM_11`
- _... and 33 more_

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 통장코드 | 통장코드 |  |
| 2 | 계정과목 | 계정과목 |  |
| 3 | 거래일자 | 거래일자 |  |
| 4 | 출금액 | 출금액 |  |
| 5 | 입금액 | 입금액 |  |
| 6 | 잔액 | 잔액 |  |
| 7 | 의뢰인 | 의뢰인 |  |
| 8 | 상대계좌번호 | 상대계좌번호 |  |
| 9 | 상대은행 | 상대은행 |  |
| 10 | 거래구분 | 거래구분 |  |
| 11 | 내용 | 내용 |  |
| 12 | 증빙 | 증빙 |  |
| 13 | 거래처명 | 거래처명 |  |
|  | 시재년월 | 시재년월 |  |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 계정과목 | NM_CODE |  |

**`Grid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 증빙(선택) | NM_CODE |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 통장코드 | 본부명 |  |
| 1 | 사업단명 | 본부명 |  |
| 2 | 계정과목 | 업로드일자 | ####-##-## |
| 2 | 업로드일자 | 업로드일자 | ####-##-## |
| 3 | 거래일자 | 업로드건수 |  |
| 3 | 업로드건수 | 업로드건수 |  |
| 4 | 출금액 | 출금액 |  |
| 5 | 입금액 | 입금액 |  |
| 6 | 잔액 | 잔액 |  |
| 7 | 의뢰인 | 의뢰인 |  |
| 8 | 상대계좌번호 | 상대계좌번호 |  |
| 9 | 상대은행 | 상대은행 |  |
| 10 | 거래구분 | 거래구분 |  |
| 11 | 내용 | 내용 |  |
| 12 | 증빙(선택) | 증빙 |  |
| 13 | 거래처명 | 거래처명 |  |
| 14 | 등록자정보 | 점포코드 |  |
| 14 | 사업단 | 점포코드 |  |
| 15 | 등록사원코드 | 등록사원코드 |  |
| 16 | 일련번호 | 일련번호 |  |
|  | 업로드 자료 | 시재년월 | ####-## |
|  | 시재년월 | 시재년월 | ####-## |
|  | 시재년월 | 시재년월 | ####-## |

**`exGrid00` (format=`f_search`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 시재년월 | 시재년월 | ####-## |
| 2 | 통장코드 | 통장코드 |  |
| 3 | 계정과목 | 계정과목 |  |
| 4 | 거래일자 | 거래일시 |  |
| 5 | 출금액 | 출금액 |  |
| 6 | 입금액 | 입금액 |  |
| 7 | 잔액 | 잔액 |  |
| 8 | 의뢰인 | 의뢰인 |  |
| 9 | 상대계좌번호 | 상대계좌번호 |  |
| 10 | 상대은행 | 상대은행 |  |
| 11 | 거래구분 | 거래구분 |  |
| 12 | 내용 | 내용 |  |
| 13 | 증빙(선택) | 증빙 |  |
| 14 | 거래처명 | 거래처명 |  |
| 15 | 파일첨부 | 파일명 |  |
|  | 결과조회 | 본부명 |  |
|  | 사업단 | 본부명 |  |

**`exGrid01` (format=`f_search`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 시재년월 | 시재년월 | ####-## |
| 2 | 통장코드 | 통장코드 |  |
| 3 | 계정과목 | 계정과목 |  |
| 4 | 거래일자 | 거래일시 |  |
| 5 | 출금액 | 출금액 |  |
| 6 | 입금액 | 입금액 |  |
| 7 | 잔액 | 잔액 |  |
| 8 | 의뢰인 | 의뢰인 |  |
| 9 | 상대계좌번호 | 상대계좌번호 |  |
| 10 | 상대은행 | 상대은행 |  |
| 11 | 거래구분 | 거래구분 |  |
| 12 | 내용 | 내용 |  |
| 13 | 증빙(선택) | 증빙 |  |
| 14 | 거래처명 | 거래처명 |  |
| 15 | 파일첨부 | 파일명 |  |
|  | 결과조회 | 본부명 |  |
|  | 사업단 | 본부명 |  |

### Buttons (23)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_search`: **결과조회** → `fn_search`
- `btn_06`: **업로드삭제** → `div_search_btn_search02_onclick`
- `Button00`: **통장 시재 마감처리** → `Tab00_tabpage1_Div00_Button00_onclick`
- `Button01`: **닫기** → `Tab00_tabpage1_Div00_Button01_onclick`
- `btn_Excel`: **엑셀파일열기** → `Tab00_tabpage1_btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **양식다운로드** → `Tab00_tabpage1_btn_ExcelFormDown_onclick`
- `btn_03`: **엑셀받기** → `Tab00_tabpage1_Button03_onclick`
- `btn_01`: **행추가** → `Tab00_tabpage1_Button01_onclick`
- `btn_02`: **행삭제** → `Tab00_tabpage1_Button02_onclick`
- `btn_05`: **사업단마감** → `Tab00_tabpage1_btn_search01_onclick`
- `btn_04`: **엑셀저장** → `Tab00_tabpage1_btn_search00_onclick`
- `btn_search`: **검색** → `fn_search2`
- `btn_addFile`: **파일첨부** → `btn_addFile_onclick`
- `btn_delFile`: **파일삭제** → `btn_delFile_onclick`
- `btn_downFile`: **다운로드** → `btn_downFile_onclick`
- `btn_close`: **닫기** → `Div01_btn_close_onclick`
- `btn_close`: **닫기** → `Div02_btn_close_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (4)

- **[range]** `fRow > -1` → 상단 시재년월과 엑셀의 시재년월이 다른 건이 있습니다. 확인 후 진행하세요.
- **[range]** `fRow > -1` → 증빙이 잘못 입력되어 저장이 불가합니다. 증빙항목 수정 후 진행하세요.
- **[business]** `nFileNM == ''` → 파일이 없습니다 !
- **[business]** `vFile_up` → 파일 업로드 오류
