# Company\AuthEmpPgm.xfdl

## API Calls (7)

**1. line 87** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_userList=ds_output

**2. line 107** — callback: `fn_afterSearchMnu`
- args: `"NO_EMP="+sNoEmp`
- outDatasets: ds_list=ds_output

**3. line 155** — callback: `fn_afterSave`
- args: `"NO_EMP="+sNoEmp`
- inDatasets: ds_input=ds_list:U

**4. line 225** — callback: ``
- args: `ynUse=1`
- outDatasets: ds_mnMaster=ds_output

**5. line 286** — callback: `fn_afterSearch`
- args: `구분=s1`
- outDatasets: ds_authority=ds_output

**6. line 606** — callback: `fn_afterAuthSave`
- inDatasets: ds_input=ds_input2

**7. line 636** — callback: `fn_afterSearch`
- args: `"GBN=s CD_AUTHGROP="+cdAuthGrop`
- outDatasets: ds_copy=ds_output

## DTOs (Datasets)

### `ds_authority` (6 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| NM_KORNAME | string | 32 |
| NO_EMP | string | 32 |
| CD_JOBRES | string | 32 |
| CD_AUTHORITY | string | 32 |
| YN_RETIRE | string | 32 |

### `ds_input2` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| GBN | STRING | 256 |
| copy_uID | STRING | 256 |
| paste_uID | string | 32 |

### `ds_list` (85 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| CD_PARENT | STRING | 15 |
| NO_LEVEL | BIGDECIMAL | 20 |
| CD_PROGRAMGBN | STRING | 50 |
| YN_USE | STRING | 1 |
| YN_MNU | STRING | 1 |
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
| B_SAVE | STRING | 1 |
| B_NEW | STRING | 1 |
| B_DEL | STRING | 1 |
| B_VIEW | STRING | 1 |
| B_PRT | STRING | 1 |
| B_EXCEL | STRING | 1 |
| B_YN_01 | STRING | 1 |
| B_YN_02 | STRING | 1 |
| B_YN_03 | STRING | 1 |
| B_YN_04 | STRING | 1 |
| B_YN_05 | STRING | 1 |
| B_YN_06 | STRING | 1 |
| B_YN_07 | STRING | 1 |
| B_YN_08 | STRING | 1 |
| B_YN_09 | STRING | 1 |
| B_YN_10 | STRING | 1 |
| B_YN_11 | STRING | 1 |
| B_YN_12 | STRING | 1 |
| B_YN_13 | STRING | 1 |
| B_YN_14 | STRING | 1 |
| B_YN_15 | STRING | 1 |
| B_YN_16 | STRING | 1 |
| B_YN_17 | STRING | 1 |
| B_YN_18 | STRING | 1 |
| B_YN_19 | STRING | 1 |
| B_YN_20 | STRING | 1 |

### `ds_mnMaster` (62 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| CD_PARENT | STRING | 15 |
| NO_LEVEL | BIGDECIMAL | 20 |
| BOARD_ID | STRING | 256 |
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
| MENU_IDX | INT | 256 |
| MENU_BO_IDX | INT | 256 |
| MENU_BOLD | STRING | 1 |
| MENU_BOLD_COLOR | STRING | 50 |
| REG_NOEMP | STRING | 10 |
| REG_DATE | DATETIME | 23 |
| EDT_DATE | DATETIME | 23 |

### `ds_userList` (5 cols)

| Column | Type | Size |
|---|---|---|
| ID_USER | string | 32 |
| NO_EMP | string | 32 |
| NM_KORNAME | string | 32 |
| CD_JOBRES | string | 32 |
| CD_AUTHORITY | string | 32 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (57)
- `st_STitle`: 사용자정보
- `st_STitle00`: 메뉴
- `sta_dept`: 조직
- `sta_nmKorname`: 성명
- `sta_noEmp`: 사번
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 권한
- `stc_01`: 15
- `stc_06`: 15
- `sta_cdJobres`: 직급
- `stc_07`: 15
- `stc_08`: 15
- `sta_ynRetire`: 퇴직자
- `stc_10`: 15
- `sta_ynRetire00`: 권한복사
- `stc_11`: 15
- `stc_12`: 15
- `Static00`: =>
- `sta_ynRetire01`: 권한삭제
- `stc_13`: 15
- `stc_40`: 15
- `stc_00`: 15
- `sta_gridListCnt2`: [총 <b v='true'>0</b> 건]
- `stc_01`: 3
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_authBtn01`: 버튼1
- `stc_authBtn02`: 버튼2
- `stc_authBtn03`: 버튼3
- `stc_authBtn04`: 버튼4
- `stc_authBtn05`: 버튼5
- `stc_authBtn06`: 버튼6
- `stc_authBtn07`: 버튼7
- _... and 17 more_

### Input Controls (56)
- **Edit** (25): edt_nmKorname, edt_noEmp, edt_FPnm, edt_FPnm2, edt_FPnm3, edt_btn01Nm, edt_btn02Nm, edt_btn03Nm, edt_btn04Nm, edt_btn05Nm, edt_btn06Nm, edt_btn07Nm, edt_btn08Nm, edt_btn09Nm, edt_btn10Nm, edt_btn11Nm, edt_btn12Nm, edt_btn13Nm, edt_btn14Nm, edt_btn15Nm, edt_btn16Nm, edt_btn17Nm, edt_btn18Nm, edt_btn1
- **Combo** (3): cbo_cdAuthority, cbo_cdJobres, cbo_cdAuthority
- **Radio** (1): Radio00
- **CheckBox** (27): chk_ynRetire, chk_btnYn01, chk_btnYn02, chk_btnYn03, chk_btnYn04, chk_btnYn05, chk_btnYn06, chk_btnYn07, chk_btnYn08, chk_btnYn09, chk_btnYn10, chk_btnYn11, chk_btnYn12, chk_btnYn13, chk_btnYn14, chk_btnYn15, chk_btnYn16, chk_btnYn17, chk_btnYn18, chk_btnYn19, chk_btnYn20, chk_btnSave, chk_btnNew, c

### Combo/Radio Options
- **Radio00** (Radio): 0=접기 | 1=열기

### UI ↔ Dataset Bindings (49)
- `div_search.edt_nmKorname.value` ↔ `ds_input.NM_KORNAME`
- `div_search.edt_noEmp.value` ↔ `ds_input.NO_EMP`
- `div_search.chk_ynRetire.value` ↔ `ds_input.YN_RETIRE`
- `div_detail.edt_btn01Nm.value` ↔ `ds_list.BTN_NAM_01`
- `div_detail.chk_btnNew.value` ↔ `ds_list.B_NEW`
- `div_detail.chk_btnSave.value` ↔ `ds_list.B_SAVE`
- `div_detail.chk_btnDelete.value` ↔ `ds_list.B_DEL`
- `div_detail.chk_btnView.value` ↔ `ds_list.B_VIEW`
- `div_detail.chk_btnPrint.value` ↔ `ds_list.B_PRT`
- `div_detail.chk_btnExcel.value` ↔ `ds_list.B_EXCEL`
- `div_detail.chk_btnYn01.value` ↔ `ds_list.B_YN_01`
- `div_detail.edt_btn02Nm.value` ↔ `ds_list.BTN_NAM_02`
- `div_detail.chk_btnYn02.value` ↔ `ds_list.B_YN_02`
- `div_detail.edt_btn03Nm.value` ↔ `ds_list.BTN_NAM_03`
- `div_detail.edt_btn04Nm.value` ↔ `ds_list.BTN_NAM_04`
- `div_detail.edt_btn05Nm.value` ↔ `ds_list.BTN_NAM_05`
- `div_detail.edt_btn06Nm.value` ↔ `ds_list.BTN_NAM_06`
- `div_detail.edt_btn07Nm.value` ↔ `ds_list.BTN_NAM_07`
- `div_detail.edt_btn08Nm.value` ↔ `ds_list.BTN_NAM_08`
- `div_detail.edt_btn09Nm.value` ↔ `ds_list.BTN_NAM_09`
- `div_detail.edt_btn10Nm.value` ↔ `ds_list.BTN_NAM_10`
- `div_detail.edt_btn11Nm.value` ↔ `ds_list.BTN_NAM_11`
- `div_detail.edt_btn12Nm.value` ↔ `ds_list.BTN_NAM_12`
- `div_detail.edt_btn13Nm.value` ↔ `ds_list.BTN_NAM_13`
- `div_detail.edt_btn14Nm.value` ↔ `ds_list.BTN_NAM_14`
- `div_detail.edt_btn15Nm.value` ↔ `ds_list.BTN_NAM_15`
- `div_detail.edt_btn16Nm.value` ↔ `ds_list.BTN_NAM_16`
- `div_detail.edt_btn17Nm.value` ↔ `ds_list.BTN_NAM_16`
- `div_detail.edt_btn18Nm.value` ↔ `ds_list.BTN_NAM_18`
- `div_detail.edt_btn19Nm.value` ↔ `ds_list.BTN_NAM_19`
- _... and 19 more_

### Grid Columns

**`grd_list2` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 프로그램ID | CD_PROGRAM |  |
| 2 | 사용유무 | YN_USE |  |
| 3 | 메뉴제외 | YN_MNU |  |
| 4 | 신규 | BTN_NEW |  |
| 5 | 저장 | BTN_SAVE |  |
| 6 | 삭제 | BTN_DEL |  |
| 7 | 조회 | BTN_VIEW |  |
| 8 | 출력 | BTN_PRT |  |
| 9 | 엑셀 | BTN_EXCEL |  |
| 10 | 버튼1 | BTN_YN_01 |  |
| 11 | 버튼2 | BTN_YN_02 |  |
| 12 | 버튼3 | BTN_YN_03 |  |
| 13 | 버튼4 | BTN_YN_04 |  |
| 14 | 버튼5 | BTN_YN_05 |  |
| 15 | 버튼6 | BTN_YN_06 |  |
| 16 | 버튼7 | BTN_YN_07 |  |
| 17 | 버튼8 | BTN_YN_08 |  |
| 18 | 버튼9 | BTN_YN_09 |  |
| 19 | 버튼10 | BTN_YN_10 |  |
| 20 | 버튼11 | BTN_YN_11 |  |
| 21 | 버튼12 | BTN_YN_12 |  |
| 22 | 버튼13 | BTN_YN_13 |  |
| 23 | 버튼14 | BTN_YN_14 |  |
| 24 | 버튼15 | BTN_YN_15 |  |
| 25 | 버튼16 | BTN_YN_16 |  |
| 26 | 버튼17 | BTN_YN_17 |  |
| 27 | 버튼18 | BTN_YN_18 |  |
| 28 | 버튼19 | BTN_YN_19 |  |
| 29 | 버튼20 | BTN_YN_20 |  |
|  | 프로그램명 | NM_PROGRAM |  |

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | ID | ID_USER |  |
| 2 | 사번 | NO_EMP |  |
| 3 | 성명 | NM_KORNAME |  |
| 4 | 직급 | CD_JOBRES |  |
| 5 | 권한 | CD_AUTHORITY |  |
|  | No |  |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **...** → `div_search_Button00_onclick`
- `Button01`: **...** → `div_search_Button01_onclick`
- `Button02`: **권한복사** → `div_search_Button02_onclick`
- `Button03`: **...** → `div_search_Button03_onclick`
- `Button04`: **권한삭제** → `div_search_Button04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[business]** `` → 신규
- **[business]** `` → 삭제
- **[business]** `comSys.showMsg("C0001","Q")` → 출력
