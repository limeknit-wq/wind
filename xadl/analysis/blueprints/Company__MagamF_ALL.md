# Company\MagamF_ALL.xfdl

## API Calls (7)

**1. line 160** — callback: ``
- args: `"DB명="+gv_DB`
- outDatasets: ds_Bonbu=ds_out_bonbu

**2. line 178** — callback: ``
- args: `"마감년월=" + nYYMM`
- outDatasets: grd=ds_output

**3. line 197** — callback: `fn_afterSearch2`
- args: `"구분=s 시재구분="+nSijaeGbn+" 마감년월=" + nYYMM`
- outDatasets: ds_tab2_acc=ds_output1

**4. line 215** — callback: `fn_afterSearch3`
- args: `"구분=s 시재구분=순익 마감년월=" + nYYMM`
- outDatasets: ds_tab3_acc=ds_output1

**5. line 245** — callback: `fn_afterSave1`
- args: `"작업자="+gv_EmpCode`
- inDatasets: ds_input=grd:U

**6. line 281** — callback: `fn_afterSave`
- args: `"작업사원="+gv_EmpCode`
- inDatasets: ds_input=ds_tab2_acc:U

**7. line 324** — callback: `fn_afterSave3`
- args: `"작업사원="+gv_EmpCode`
- inDatasets: ds_input=ds_tab3_acc:U

## DTOs (Datasets)

### `ds_Bonbu` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_YN` (1 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |

### `ds_cmbLst` (3 cols)

| Column | Type | Size |
|---|---|---|
| 결과1 | STRING | 256 |
| 결과2 | STRING | 256 |
| 결과3 | STRING | 256 |

### `ds_tab2_TF` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_tab2_TF00` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| data | STRING | 256 |

### `ds_tab2_acc` (10 cols)

| Column | Type | Size |
|---|---|---|
| 시재구분 | STRING | 256 |
| 마감년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 점포마감 | STRING | 256 |
| 본사마감 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 수정사원코드 | STRING | 256 |
| 수정일자 | STRING | 256 |

### `ds_tab3_acc` (9 cols)

| Column | Type | Size |
|---|---|---|
| 시재구분 | STRING | 256 |
| 마감년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 당기순익집계마감 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 수정사원코드 | STRING | 256 |
| 수정일자 | STRING | 256 |

### `grd` (13 cols)

| Column | Type | Size |
|---|---|---|
| 마감년월 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 사업단 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 계약마감 | STRING | 256 |
| 예외처리마감 | STRING | 256 |
| 수입수수료오픈일 | STRING | 256 |
| 급여조직오픈일 | STRING | 256 |
| 급여개인오픈일 | STRING | 256 |
| 비고 | STRING | 256 |
| 작업자 | STRING | 256 |
| 수정일자 | STRING | 256 |
| 시스템일자 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (18)
- `stc_40`: 15
- `stc_04`: 10
- `sta_FPCode`: 업적년월
- `stc_05`: 15
- `stc_11`: 20
- `stc_12`: 10
- `stc_00`: 15
- `sta_FPCode00`: 마감년월
- `stc_01`: 15
- `stc_02`: 15
- `sta_caseGbn00`: 조회기준
- `stc_03`: 15
- `stc_01`: 10
- `stc_00`: 10
- `stc_00`: 10
- `stc_01`: 10
- `stc_00`: 10
- `stc_01`: 10

### Input Controls (1)
- **Radio** (1): rdo_caseGbn

### Combo/Radio Options
- **rdo_caseGbn** (Radio): 통장=통합시재시마감 | 기타=기타시재시마감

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

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사업단명 | 마감년월 | ####-## |
| 1 | 마감년월 | 마감년월 | ####-## |
| 1 | 마감년월 | 마감년월 | ####-## |
| 2 | 계약마감 | 당기순익집계마감 |  |
| 2 | 사업단 | 당기순익집계마감 |  |
| 2 | 당기순익집계마감 | 당기순익집계마감 |  |
| 3 | 예외처리마감 | 등록사원코드 |  |
| 3 | 사업단마감 | 등록사원코드 |  |
| 3 | 등록사원 | 등록사원코드 |  |
| 4 | 수입수수료오픈일 | 등록일자 |  |
| 4 | 본사마감 | 등록일자 |  |
| 4 | 등록일자 | 등록일자 |  |
| 5 | 급여조직오픈일 | 수정사원코드 |  |
| 5 | 등록사원 | 수정사원코드 |  |
| 5 | 수정사원 | 수정사원코드 |  |
| 6 | 급여개인오픈일 | 수정일자 |  |
| 6 | 등록일자 | 수정일자 |  |
| 6 | 수정일자 | 수정일자 |  |
| 7 | 비고 | 수정사원코드 |  |
| 7 | 수정사원 | 수정사원코드 |  |
| 8 | 작업자 | 수정일자 |  |
| 8 | 수정일자 | 수정일자 |  |
|  | 마감년월 | 시재구분 |  |
|  | 마감구분 | 시재구분 |  |
|  | 마감구분 | 시재구분 |  |

### Buttons (12)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `Tab00_tabpage1_Button00_onclick`
- `btn_02`: **행삭제** → `Tab00_tabpage1_Button01_onclick`
- `btn_03`: **행추가** → `Tab00_tabpage2_Button00_onclick`
- `btn_04`: **행삭제** → `Tab00_tabpage2_Button01_onclick`
- `btn_05`: **행추가** → `Tab00_tabpage3_Button00_onclick`
- `btn_06`: **행삭제** → `Tab00_tabpage3_Button01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
