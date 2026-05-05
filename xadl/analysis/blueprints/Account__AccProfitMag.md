# Account\AccProfitMag.xfdl

## API Calls (10)

**1. line 104** — callback: `fn_afterCommonSet`
- args: `"대표코드="+sDcode`

**2. line 131** — callback: ``
- args: `"대표코드="+sDcode`

**3. line 151** — callback: `fn_afterMagam`
- args: `"구분=k 시재구분=통장 마감년월=" + nYYMM +" 점포코드="+	deptCode`
- outDatasets: ds_deptMagam=ds_output1

**4. line 197** — callback: `fn_afterSearch`
- args: `구분=S`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**5. line 241** — callback: `fn_afterSearch`
- args: `sArg`
- inDatasets: ds_input=ds_input2

**6. line 331** — callback: `fn_afterSearch`
- args: `cdProgramGbn="
		  + " nmProgram="
		  + " url="
		  + " ynUse=1`
- outDatasets: ds_list3_tree=ds_output

**7. line 350** — callback: `fn_afterSearch`
- args: `"메뉴코드="+cd_program`
- outDatasets: ds_list3=ds_output3

**8. line 633** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**9. line 760** — callback: `fn_afterSave2`
- args: `"작업사원="+gv_EmpCode+" 시재구분=통장 마감년월="+nYYMM+" 점포코드="+sBonbuCode`
- inDatasets: ds_input=ds_deptMagam:U

**10. line 837** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_input_B:U

## DTOs (Datasets)

### `ds_Bonbu` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_Jijum` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_Jisa` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_Team` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 시작년월 | STRING | 6 |
| 종료년월 | STRING | 6 |

### `ds_input_B` (2 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 업적년월 | STRING | 6 |

### `ds_list` (15 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 본부명 | STRING | 256 |
| 이전자금 | STRING | 256 |
| 현금시상 | STRING | 256 |
| 물품 | STRING | 256 |
| 사업소득 | STRING | 256 |
| 사업소득_비율 | STRING | 256 |
| 근로소득 | STRING | 256 |
| 근로소득_비율 | STRING | 256 |
| 판매관리비 | STRING | 256 |
| 판매관리비_비율 | STRING | 256 |
| 영업외손익 | STRING | 256 |
| 당기순이익 | STRING | 256 |
| 합계 | STRING | 256 |

### `ds_yn` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

## UI Components

### Labels (18)
- `stc_40`: 15
- `stc_09`: 20
- `stc_04`: 10
- `stc_05`: 15
- `sta_dept01`: 사업단
- `stc_11`: 20
- `stc_15`: 5
- `stc_12`: 10
- `stc_13`: 15
- `sta_FPCode00`: 당기순익집계
- `stc_01`: 15
- `stc_03`: 15
- `sta_FPCode01`: 업적년월
- `Static00`: 판관비,영업외손익,당기순익 자동집계
- `stc_00`: 15
- `stc_06`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 손익관리

### UI ↔ Dataset Bindings (57)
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
- `chk_btnYn11.value` ↔ `ds_list.BTN_YN_11`
- `edt_btn12Nm.value` ↔ `ds_list.BTN_NAM_12`
- _... and 27 more_

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수수료 | 업적년월 |  |
| 1 | 귀속월 | 업적년월 |  |
| 2 | 합계 | 합계 |  |
| 3 | 이전자금 | 이전자금 |  |
| 4 | 현금시상 | 현금시상 |  |
| 5 | 물품 | 물품 |  |
| 6 | 사업소득 | 사업소득 |  |
| 6 | 사업소득 | 사업소득 |  |
| 7 | 비율(%) | 사업소득_비율 |  |
| 8 | 근로소득 | 근로소득 |  |
| 8 | 근로소득 | 근로소득 |  |
| 9 | 비율(%) | 근로소득_비율 |  |
| 10 | 판매관리비 | 판매관리비 |  |
| 10 | 판매관리비 | 판매관리비 |  |
| 11 | 비율(%) | 판매관리비_비율 |  |
| 12 | 영업외손익 | 영업외손익 |  |
| 13 | 당기순이익 | 당기순이익 |  |
|  | 사업단 | 본부명 |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_search02`: **당기순익집계** → `div_search_btn_search02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
