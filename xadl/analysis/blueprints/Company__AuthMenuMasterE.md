# Company\AuthMenuMasterE.xfdl

## API Calls (4)

**1. line 51** — callback: `fn_afterSearchParent`
- outDatasets: ds_cdParent=ds_output

**2. line 85** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 148** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 412** — callback: `fn_afterGetBoIdx`
- args: `"CD_PROGRAM="+sCD_PROGRAM`
- outDatasets: ds_bo_idx=ds_output

## DTOs (Datasets)

### `ds_bo_idx` (1 cols)

| Column | Type | Size |
|---|---|---|
| MENU_BO_IDX | STRING | 256 |

### `ds_cdParent` (4 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| MNU | STRING | 117 |
| NO_LEVEL | BIGDECIMAL | 20 |

### `ds_cdParentSearch` (4 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| MNU | STRING | 117 |
| NO_LEVEL | BIGDECIMAL | 20 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| cdProgramGbn | string | 32 |
| nmProgram | string | 32 |
| url | STRING | 256 |
| ynUse | STRING | 256 |

### `ds_list` (62 cols)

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

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (51)
- `sta_cdParentSearch`: 시스템구분
- `sta_nmProgram`: 프로그램이름
- `sta_url`: URL
- `sta_ynUse`: 사용여부
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_10`: 15
- `stc_00`: 15
- `stc_01`: 15
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 15
- `stc_cdProgram`: 프로그램ID
- `stc_nmProgram`: 프로그램명
- `stc_cdParent`: 상위메뉴코드
- `stc_cdProgramGbn`: 프로그램구분
- `stc_noDisplay`: 순서
- `stc_noLevel`: 레벨
- `stc_url`: URL
- `stc_authBtn01`: 버튼1
- `stc_authBtn02`: 버튼2
- `stc_authBtn03`: 버튼3
- `stc_authBtn04`: 버튼4
- `stc_authBtn05`: 버튼5
- `stc_authBtn06`: 버튼6
- `stc_authBtn07`: 버튼7
- `stc_authBtn08`: 버튼8
- `stc_authBtn09`: 버튼9
- `stc_authBtn10`: 버튼10
- `stc_authBtn11`: 버튼11
- `stc_authBtn12`: 버튼12
- `stc_authBtn13`: 버튼13
- `stc_authBtn14`: 버튼14
- `stc_authBtn15`: 버튼15
- `stc_authBtn16`: 버튼16
- `stc_authBtn17`: 버튼17
- `stc_authBtn18`: 버튼18
- `stc_authBtn19`: 버튼19
- _... and 11 more_

### Input Controls (62)
- **Edit** (28): edt_nmProgram, edt_url, edt_cdProgram, edt_nmProgram, edt_noLevel, edt_url, edt_btn01Nm, edt_btn02Nm, edt_btn03Nm, edt_btn04Nm, edt_btn05Nm, edt_btn06Nm, edt_btn07Nm, edt_btn08Nm, edt_btn09Nm, edt_btn10Nm, edt_btn11Nm, edt_btn12Nm, edt_btn13Nm, edt_btn14Nm, edt_btn15Nm, edt_btn16Nm, edt_btn17Nm, edt
- **Combo** (4): cbo_cdParent, cbo_ynUse, cbo_cdParent, cbo_cdProgramGbn
- **Radio** (1): Radio00
- **CheckBox** (28): chk_ynUse, chk_btnYn01, chk_btnYn02, chk_btnYn03, chk_btnYn04, chk_btnYn05, chk_btnYn06, chk_btnYn07, chk_btnYn08, chk_btnYn09, chk_btnYn10, chk_btnYn11, chk_btnYn12, chk_btnYn13, chk_btnYn14, chk_btnYn15, chk_btnYn16, chk_btnYn17, chk_btnYn18, chk_btnYn19, chk_btnYn20, chk_btnSave, chk_btnNew, chk_
- **MaskEdit** (1): mae_noDisplay

### Combo/Radio Options
- **cbo_ynUse** (Combo): - 전체 - | 1=사용 | 0=미사용
- **Radio00** (Radio): 0=접기 | 1=열기

### UI ↔ Dataset Bindings (60)
- `div_detail.edt_cdProgram.value` ↔ `ds_list.CD_PROGRAM`
- `div_detail.edt_nmProgram.value` ↔ `ds_list.NM_PROGRAM`
- `div_detail.cbo_cdParent.value` ↔ `ds_list.CD_PARENT`
- `div_detail.cbo_cdProgramGbn.value` ↔ `ds_list.CD_PROGRAMGBN`
- `div_detail.edt_noLevel.value` ↔ `ds_list.NO_LEVEL`
- `div_detail.edt_url.value` ↔ `ds_list.URL`
- `div_detail.chk_ynUse.value` ↔ `ds_list.YN_USE`
- `div_detail.edt_btn01Nm.value` ↔ `ds_list.BTN_NAM_01`
- `div_detail.chk_btnYn01.value` ↔ `ds_list.BTN_YN_01`
- `div_detail.edt_btn02Nm.value` ↔ `ds_list.BTN_NAM_02`
- `div_detail.chk_btnYn02.value` ↔ `ds_list.BTN_YN_02`
- `div_detail.edt_btn03Nm.value` ↔ `ds_list.BTN_NAM_03`
- `div_detail.chk_btnYn03.value` ↔ `ds_list.BTN_YN_03`
- `div_detail.edt_btn04Nm.value` ↔ `ds_list.BTN_NAM_04`
- `div_detail.chk_btnYn04.value` ↔ `ds_list.BTN_YN_04`
- `div_detail.edt_btn05Nm.value` ↔ `ds_list.BTN_NAM_05`
- `div_detail.chk_btnYn05.value` ↔ `ds_list.BTN_YN_05`
- `div_detail.edt_btn06Nm.value` ↔ `ds_list.BTN_NAM_06`
- `div_detail.chk_btnYn06.value` ↔ `ds_list.BTN_YN_06`
- `div_detail.edt_btn07Nm.value` ↔ `ds_list.BTN_NAM_07`
- `div_detail.chk_btnYn07.value` ↔ `ds_list.BTN_YN_07`
- `div_detail.edt_btn08Nm.value` ↔ `ds_list.BTN_NAM_08`
- `div_detail.chk_btnYn08.value` ↔ `ds_list.BTN_YN_08`
- `div_detail.edt_btn09Nm.value` ↔ `ds_list.BTN_NAM_09`
- `div_detail.chk_btnYn09.value` ↔ `ds_list.BTN_YN_09`
- `div_detail.edt_btn10Nm.value` ↔ `ds_list.BTN_NAM_10`
- `div_detail.chk_btnYn10.value` ↔ `ds_list.BTN_YN_10`
- `div_detail.edt_btn11Nm.value` ↔ `ds_list.BTN_NAM_11`
- `div_detail.chk_btnYn11.value` ↔ `ds_list.BTN_YN_11`
- `div_detail.edt_btn12Nm.value` ↔ `ds_list.BTN_NAM_12`
- _... and 30 more_

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 프로그램ID | CD_PROGRAM |  |
| 2 | 상위메뉴코드 | CD_PARENT |  |
| 3 | 레벨 | NO_LEVEL |  |
| 4 | 프로그램 구분 | CD_PROGRAMGBN |  |
| 5 | 사용유무 | YN_USE |  |
| 6 | 프로그램 URL | URL |  |
| 7 | 순서 | NO_DISPLAY |  |
| 8 | 신규 | BTN_NEW |  |
| 9 | 저장 | BTN_SAVE |  |
| 10 | 삭제 | BTN_DEL |  |
| 11 | 조회 | BTN_VIEW |  |
| 12 | 출력 | BTN_PRT |  |
| 13 | 엑셀 | BTN_EXCEL |  |
| 14 | 버튼명1 | BTN_NAM_01 |  |
| 15 | 버튼사용1 | BTN_YN_01 |  |
| 16 | 버튼명2 | BTN_NAM_02 |  |
| 17 | 버튼사용2 | BTN_YN_02 |  |
| 18 | 버튼명3 | BTN_NAM_03 |  |
| 19 | 버튼사용3 | BTN_YN_03 |  |
| 20 | 버튼명4 | BTN_NAM_04 |  |
| 21 | 버튼사용4 | BTN_YN_04 |  |
| 22 | 버튼명5 | BTN_NAM_05 |  |
| 23 | 버튼사용5 | BTN_YN_05 |  |
| 24 | 버튼명6 | BTN_NAM_06 |  |
| 25 | 버튼사용6 | BTN_YN_06 |  |
| 26 | 버튼명7 | BTN_NAM_07 |  |
| 27 | 버튼사용7 | BTN_YN_07 |  |
| 28 | 버튼명8 | BTN_NAM_08 |  |
| 29 | 버튼사용8 | BTN_YN_08 |  |
| 30 | 버튼명9 | BTN_NAM_09 |  |
| 31 | 버튼사용9 | BTN_YN_09 |  |
| 32 | 버튼명10 | BTN_NAM_10 |  |
| 33 | 버튼사용10 | BTN_YN_10 |  |
| 34 | 버튼명11 | BTN_NAM_11 |  |
| 35 | 버튼사용11 | BTN_YN_11 |  |
| 36 | 버튼명12 | BTN_NAM_12 |  |
| 37 | 버튼사용12 | BTN_YN_12 |  |
| 38 | 버튼명13 | BTN_NAM_13 |  |
| 39 | 버튼사용13 | BTN_YN_13 |  |
| 40 | 버튼명14 | BTN_NAM_14 |  |
| 41 | 버튼사용14 | BTN_YN_14 |  |
| 42 | 버튼명15 | BTN_NAM_15 |  |
| 43 | 버튼사용15 | BTN_YN_15 |  |
| 44 | 버튼명16 | BTN_NAM_16 |  |
| 45 | 버튼사용16 | BTN_YN_16 |  |
| 46 | 버튼명17 | BTN_NAM_17 |  |
| 47 | 버튼사용17 | BTN_YN_17 |  |
| 48 | 버튼명18 | BTN_NAM_18 |  |
| 49 | 버튼사용18 | BTN_YN_18 |  |
| 50 | 버튼명19 | BTN_NAM_19 |  |
| 51 | 버튼사용19 | BTN_YN_19 |  |
| 52 | 버튼명20 | BTN_NAM_20 |  |
| 53 | 버튼사용20 | BTN_YN_20 |  |
|  | 프로그램명 | NM_PROGRAM |  |

### Buttons (13)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **수정** → `fn_edit`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **행삭제** → `btn_03_onclick`
- `btn_02`: **행추가** → `btn_02_onclick`
- `btn_01`: **행삽입** → `btn_01_onclick`
- `MENU_MEMO`: **[필독]사용방법 등록** → `div_detail_MENU_MEMO_onclick`
- `Button00`: **...** → `div_detail_Button00_onclick`
- `btn_04`: **행복사** → `btn_04_onclick`
- `Button01`: **메뉴 사용자 관리** → `div_detail_Button01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (4)

- **[business]** `` → 수정
- **[business]** `` → 삭제
- **[business]** `!comValid.isValid(div_detail)) return; //저장하시겠습니까 질의 if(comSys.showMsg("C0001","` → 출력
- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
