# Company\AuthMenuUserList.xfdl

## API Calls (6)

**1. line 49** — callback: `fn_afterSearchParent`
- outDatasets: ds_cdParent=ds_output

**2. line 76** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input00
- outDatasets: ds_list=ds_output

**3. line 139** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**4. line 264** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_menu=ds_output

**5. line 292** — callback: `fn_afterSearch`
- inDatasets: ds_input00=ds_input00
- outDatasets: ds_list=ds_output

**6. line 458** — callback: `fn_afterGetBoIdx`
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

### `ds_input00` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| MenuCode | string | 32 |
| MenuNam | STRING | 256 |
| MenuYN | STRING | 256 |
| DeptCD | STRING | 256 |

### `ds_list` (66 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 직책 | STRING | 256 |
| 권한명 | STRING | 256 |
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
| REG_NOEMP | STRING | 10 |
| REG_DATE | DATETIME | 23 |
| EDT_DATE | DATETIME | 23 |

### `ds_menu` (60 cols)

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

### Labels (19)
- `sta_cdParentSearch`: 시스템구분
- `sta_nmProgram`: 프로그램이름
- `sta_ynUse`: 사용여부
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_10`: 15
- `stc_00`: 15
- `stc_01`: 15
- `stc_02`: 15
- `stc_05`: 15
- `stc_06`: 20
- `stc_07`: 10
- `sta_cdParentSearch00`: 조직
- `stc_08`: 15
- `Static02`: 프로그램 메뉴 목록
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Input Controls (4)
- **Edit** (1): edt_nmProgram
- **Combo** (2): cbo_cdParent, cbo_ynUse
- **Radio** (1): Radio00

### Combo/Radio Options
- **cbo_ynUse** (Combo): - 전체 - | 1=사용 | 0=미사용
- **Radio00** (Radio): 0=접기 | 1=열기

### UI ↔ Dataset Bindings (2)
- `div_search.cbo_cdParent.value` ↔ `ds_input.cdProgramGbn`
- `div_search.cbo_ynUse.value` ↔ `ds_input.ynUse`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 프로그램명 | NM_PROGRAM |  |

**`grd_list2` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 직책 | 직책 |  |
| 5 | 권한 | 권한명 |  |
| 6 | 사용유무 | YN_USE |  |
| 7 | 신규 | BTN_NEW |  |
| 8 | 저장 | BTN_SAVE |  |
| 9 | 삭제 | BTN_DEL |  |
| 10 | 조회 | BTN_VIEW |  |
| 11 | 출력 | BTN_PRT |  |
| 12 | 엑셀 | BTN_EXCEL |  |
| 13 | 버튼1 | BTN_YN_01 |  |
| 14 | 버튼2 | BTN_YN_02 |  |
| 15 | 버튼3 | BTN_YN_03 |  |
| 16 | 버튼4 | BTN_YN_04 |  |
| 17 | 버튼5 | BTN_YN_05 |  |
| 18 | 버튼6 | BTN_YN_06 |  |
| 19 | 버튼7 | BTN_YN_07 |  |
| 20 | 버튼8 | BTN_YN_08 |  |
| 21 | 버튼9 | BTN_YN_09 |  |
| 22 | 버튼10 | BTN_YN_10 |  |
| 23 | 버튼11 | BTN_YN_11 |  |
| 24 | 버튼12 | BTN_YN_12 |  |
| 25 | 버튼13 | BTN_YN_13 |  |
| 26 | 버튼14 | BTN_YN_14 |  |
| 27 | 버튼15 | BTN_YN_15 |  |
| 28 | 버튼16 | BTN_YN_16 |  |
| 29 | 버튼17 | BTN_YN_17 |  |
| 30 | 버튼18 | BTN_YN_18 |  |
| 31 | 버튼19 | BTN_YN_19 |  |
| 32 | 버튼20 | BTN_YN_20 |  |
|  | 사번 | 사원코드 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_edit`: **수정** → `fn_edit`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (5)

- **[business]** `!comValid.isValid(div_search)) return; fn_getMenu(); // 왼쪽 메뉴가져오기. fsp_clear(); ` → 수정
- **[business]** `!comValid.isValid(div_search)) return; fn_getMenu(); // 왼쪽 메뉴가져오기. fsp_clear(); ` → 삭제
- **[business]** `!comValid.isValid(div_detail)) return; //저장하시겠습니까 질의 if(comSys.showMsg("C0001","` → 출력
- **[business]** `comSys.showMsg("C0001","Q")` → 엑셀
- **[business]** `ds_list.rowcount == 0` → 복사할 행이 없습니다.
