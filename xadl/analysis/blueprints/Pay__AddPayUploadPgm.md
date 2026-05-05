# Pay\AddPayUploadPgm.xfdl

## API Calls (3)

**1. line 66** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 121** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 407** — callback: `fn_afterDeptSearch`
- args: `"MOD=EX ACCYYMM=" + sYYMM + " CD_DEPT="+sCD_DEPT`
- outDatasets: ds_dept=ds_output

## DTOs (Datasets)

### `ds_dept` (4 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 지점명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 20 |
| NM_EMP | STRING | 50 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| MOD | STRING | 2 |
| ACCYYMM | STRING | 12 |
| CD_DEPT | STRING | 20 |
| NO_EMP | STRING | 20 |
| NM_EMP | STRING | 30 |

### `ds_list` (19 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 10 |
| NM_KORNAME | STRING | 30 |
| ACCITEMNAME | STRING | 30 |
| PAY_AMOUNT | BIGDECIMAL | 20 |
| TAX_YN | STRING | 1 |
| DDT_YN | STRING | 1 |
| SEQNO | STRING | 20 |
| CD_BRANCH | STRING | 10 |
| 지점명 | STRING | 50 |
| ACCITEMCODE | STRING | 10 |
| REC_COUNT | INT | 6 |
| CVT_AMOUNT | BIGDECIMAL | 20 |
| CAL_AMOUNT | BIGDECIMAL | 20 |
| ADD_AMOUNT | BIGDECIMAL | 20 |
| CONTRACT_LIST | STRING | 5000 |
| USE_YN | STRING | 1 |
| CHECKED | STRING | 1 |
| ACCYYMM | STRING | 6 |
| color | STRING | 256 |

### `ds_se_sample` (7 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 사원번호 | STRING | 256 |
| 사원명 | STRING | 256 |
| 항목명 | STRING | 256 |
| 정산수수료 | STRING | 256 |
| 과세 | STRING | 256 |
| 공제 | STRING | 256 |

## UI Components

### Labels (17)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority00`: 업적년월
- `stc_03`: 15
- `stc_01`: 20
- `stc_12`: 10
- `stc_16`: 15
- `sta_cdAuthority06`: 대상FP
- `stc_14`: 15
- `stc_40`: 15
- `st_STitle`: 주의!!! 정산수수료 입력시 공제인 경우 마이너스(-) 금액을 입력하세요!!!
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_23`: 5

### Input Controls (2)
- **Edit** (2): edt_FPnm, edt_FPcd

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPnm.value` ↔ `ds_info.NM_EMP`
- `div_search.edt_FPcd.value` ↔ `ds_info.NO_EMP`

### Grid Columns

**`grd_list00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 항목명 | 항목명 |  |
| 3 | 정산수수료 | 정산수수료 |  |
| 4 | 과세 | 과세 |  |
| 5 | 공제 | 공제 |  |
|  | 사원번호 | 사원번호 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | No |  |  |
| 2 | 업적년월 | ACCYYMM | ####-## |
| 3 | 지점 | 지점명 |  |
| 4 | 지급대상 FP | NO_EMP |  |
| 4 | 사번 | NO_EMP |  |
| 5 | 성명 | NM_KORNAME |  |
| 6 | 수수료항목 | ACCITEMCODE |  |
| 6 | 코드 | ACCITEMCODE |  |
| 7 | 명 | ACCITEMNAME |  |
| 8 | 정산수수료 | PAY_AMOUNT |  |
| 9 | 과세 | TAX_YN |  |
| 10 | 공제 | DDT_YN |  |
|  |  | CHECKED |  |

### Buttons (11)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행삭제** → `btn_01_onclick`
- `btn_02`: **체크삭제** → `btn_02_onclick`
- `btn_ExcelUP`: ** 엑셀 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: ** 엑셀 양식** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `!comValid.isValid(exGrid00)) return; if(fv_excelErr == "T"` → 엑셀 자료가 잘못되었습니다. 수정 후 다시 업로드 하세요. \n\n※노란 색상 표시 참고
