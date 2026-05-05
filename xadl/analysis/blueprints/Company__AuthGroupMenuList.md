# Company\AuthGroupMenuList.xfdl

## API Calls (6)

**1. line 65** — callback: `fn_afterSearch`
- args: `"GBN=s CD_AUTHGROP="+cdAuthGrop`
- outDatasets: ds_list=ds_output

**2. line 114** — callback: `fn_afterSave`
- args: `"CD_AUTHORITY="+cdAuthGrop+" REG_NOEMP="+gv_userId`
- inDatasets: ds_input=ds_list:U

**3. line 146** — callback: `fn_afterSearchExcel`
- args: `"GBN=x CD_AUTHGROP="+cdAuthGrop`
- outDatasets: ds_list_excel=ds_output

**4. line 203** — callback: `fn_afterAuthSave`
- inDatasets: ds_input=ds_input

**5. line 234** — callback: ``
- args: `ynUse=1`
- outDatasets: ds_mnMaster=ds_output

**6. line 298** — callback: `fn_aftergetCombo`
- args: `"구분=s1 구분2=s2 회사구분="+gbn`
- outDatasets: ds_authority=ds_output", ds_orgAuth=ds_output2

## DTOs (Datasets)

### `ds_auth_copy` (6 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |

### `ds_auth_del` (6 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |

### `ds_auth_paste` (6 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |

### `ds_authority` (7 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |
| 사용여부 | STRING | 256 |
| 회사구분 | STRING | 256 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| GBN | STRING | 1 |
| COPY_AUTH | STRING | 256 |
| PASTE_AUTH | STRING | 256 |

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

### `ds_list_excel` (8 cols)

| Column | Type | Size |
|---|---|---|
| NM_PROGRAM | STRING | 100 |
| YN_USE | STRING | 1 |
| BTN_SAVE | STRING | 1 |
| BTN_NEW | STRING | 1 |
| BTN_DEL | STRING | 1 |
| BTN_VIEW | STRING | 1 |
| BTN_PRT | STRING | 1 |
| BTN_EXCEL | STRING | 1 |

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

### `ds_orgAuth` (3 cols)

| Column | Type | Size |
|---|---|---|
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (29)
- `st_STitle`: 회사구분
- `st_STitle00`: 그룹별메뉴
- `stc_01`: 3
- `sta_gridListCnt2`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `Static01`: ==>
- `Static00`: /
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
- `stc_authBtn20`: 버튼20
- `Static02`: 기능 버튼 한글명
- `stc_00`: 15

### Input Controls (25)
- **Edit** (20): edt_btn01Nm, edt_btn02Nm, edt_btn03Nm, edt_btn04Nm, edt_btn05Nm, edt_btn06Nm, edt_btn07Nm, edt_btn08Nm, edt_btn09Nm, edt_btn10Nm, edt_btn11Nm, edt_btn12Nm, edt_btn13Nm, edt_btn14Nm, edt_btn15Nm, edt_btn16Nm, edt_btn17Nm, edt_btn18Nm, edt_btn19Nm, edt_btn20Nm
- **Combo** (4): Combo00, Combo01, Combo02, Combo03
- **Radio** (1): Radio00

### Combo/Radio Options
- **Combo00** (Combo): --전체-- | 공용=공용 | csLife=csLife
- **Radio00** (Radio): 0=접기 | 1=열기

### UI ↔ Dataset Bindings (20)
- `div_detail.edt_btn01Nm.value` ↔ `ds_list.BTN_NAM_01`
- `div_detail.edt_btn02Nm.value` ↔ `ds_list.BTN_NAM_02`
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
- `div_detail.edt_btn17Nm.value` ↔ `ds_list.BTN_NAM_17`
- `div_detail.edt_btn18Nm.value` ↔ `ds_list.BTN_NAM_18`
- `div_detail.edt_btn19Nm.value` ↔ `ds_list.BTN_NAM_19`
- `div_detail.edt_btn20Nm.value` ↔ `ds_list.BTN_NAM_20`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 권한명 | 권한명 |  |
|  | 조직권한레벨 | 조직권한 |  |

**`grd_list2` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 프로그램ID | CD_PROGRAM |  |
| 2 | 사용유무 | YN_USE |  |
| 3 | 신규 | BTN_NEW |  |
| 4 | 저장 | BTN_SAVE |  |
| 5 | 삭제 | BTN_DEL |  |
| 6 | 조회 | BTN_VIEW |  |
| 7 | 출력 | BTN_PRT |  |
| 8 | 엑셀 | BTN_EXCEL |  |
| 9 | 버튼1 | BTN_YN_01 |  |
| 10 | 버튼2 | BTN_YN_02 |  |
| 11 | 버튼3 | BTN_YN_03 |  |
| 12 | 버튼4 | BTN_YN_04 |  |
| 13 | 버튼5 | BTN_YN_05 |  |
| 14 | 버튼6 | BTN_YN_06 |  |
| 15 | 버튼7 | BTN_YN_07 |  |
| 16 | 버튼8 | BTN_YN_08 |  |
| 17 | 버튼9 | BTN_YN_09 |  |
| 18 | 버튼10 | BTN_YN_10 |  |
| 19 | 버튼11 | BTN_YN_11 |  |
| 20 | 버튼12 | BTN_YN_12 |  |
| 21 | 버튼13 | BTN_YN_13 |  |
| 22 | 버튼14 | BTN_YN_14 |  |
| 23 | 버튼15 | BTN_YN_15 |  |
| 24 | 버튼16 | BTN_YN_16 |  |
| 25 | 버튼17 | BTN_YN_17 |  |
| 26 | 버튼18 | BTN_YN_18 |  |
| 27 | 버튼19 | BTN_YN_19 |  |
| 28 | 버튼20 | BTN_YN_20 |  |
|  | 프로그램명 | NM_PROGRAM |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사용여부 | YN_USE |  |
| 2 | 저장 | BTN_SAVE |  |
| 3 | 신규 | BTN_NEW |  |
| 4 | 삭제 | BTN_DEL |  |
| 5 | 조회 | BTN_VIEW |  |
| 6 | 출력 | BTN_PRT |  |
| 7 | 엑셀 | BTN_EXCEL |  |
| 8 | 버튼01 | BTN_YN_01 |  |
| 9 | 버튼02 | BTN_YN_02 |  |
| 10 | 버튼03 | BTN_YN_03 |  |
| 11 | 버튼04 | BTN_YN_04 |  |
| 12 | 버튼05 | BTN_YN_05 |  |
| 13 | 버튼06 | BTN_YN_06 |  |
| 14 | 버튼07 | BTN_YN_07 |  |
| 15 | 버튼08 | BTN_YN_08 |  |
| 16 | 버튼09 | BTN_YN_09 |  |
| 17 | 버튼10 | BTN_YN_10 |  |
| 18 | 버튼11 | BTN_YN_11 |  |
| 19 | 버튼12 | BTN_YN_12 |  |
| 20 | 버튼13 | BTN_YN_13 |  |
| 21 | 버튼14 | BTN_YN_14 |  |
| 22 | 버튼15 | BTN_YN_15 |  |
| 23 | 버튼16 | BTN_YN_16 |  |
| 24 | 버튼17 | BTN_YN_17 |  |
| 25 | 버튼18 | BTN_YN_18 |  |
| 26 | 버튼19 | BTN_YN_19 |  |
| 27 | 버튼20 | BTN_YN_20 |  |
|  | 메뉴명 | NM_PROGRAM |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **수정** → `fn_edit`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **권한복사** → `Button00_onclick`
- `Button01`: **권한삭제** → `Button01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (3)

- **[business]** `` → 수정
- **[business]** `` → 삭제
- **[business]** `comSys.showMsg("C0001","Q")` → 출력
