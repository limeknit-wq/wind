# Pay\PayEtcDeductIncome.xfdl

## API Calls (4)

**1. line 100** — callback: `fn_afterSearch`
- args: `"업적년월="	+ sDate		
		  + " 점포코드="	+ sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 141** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input=ds_list:U

**3. line 390** — callback: `fn_afterAllDelete`
- args: `"업적년월=" + delMonth
			  + " 등록사원코드=" + gv_userId`
- inDatasets: ds_input=

**4. line 466** — callback: `fn_afterBatch`
- args: `"업적년월="+sDate+" 점포코드="+sCd_Dept+" 등록사원코드="+gv_userId`
- inDatasets: ds_input=ds_input

## DTOs (Datasets)

### `ds_deduct2` (1 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |

### `ds_expt` (2 cols)

| Column | Type | Size |
|---|---|---|
| code | STRING | 256 |
| name | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 수금사원코드 | STRING | 256 |
| 수금사원명 | STRING | 256 |
| 처리사원코드 | STRING | 256 |
| 처리사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 공제구분 | STRING | 256 |
| 예외처리구분 | STRING | 256 |

### `ds_input00` (8 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 항목구분 | STRING | 256 |
| 직급 | STRING | 256 |
| 재직여부 | STRING | 256 |
| 사원명 | STRING | 256 |
| 지급대상 | STRING | 256 |

### `ds_insure2` (1 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |

### `ds_list` (29 cols)

| Column | Type | Size |
|---|---|---|
| 예외처리구분 | STRING | 20 |
| 지사장사원코드 | STRING | 10 |
| 수금사원명 | STRING | 50 |
| 수금사원코드 | STRING | 10 |
| 지급액 | BIGDECIMAL | 20 |
| 공제액 | BIGDECIMAL | 20 |
| 과표여부 | STRING | 2 |
| 기지급공제여부 | STRING | 2 |
| 원천세공제여부 | STRING | 2 |
| 지급_공제항목 | STRING | 100 |
| 비고 | STRING | 300 |
| 해당사원직접반영 | STRING | 2 |
| 분담금반영여부 | STRING | 2 |
| 시책여부 | STRING | 2 |
| 증권번호 | STRING | 50 |
| 보험사명 | STRING | 50 |
| 업적년월 | STRING | 6 |
| 일련번호 | BIGDECIMAL | 20 |
| 엑셀등록여부 | STRING | 2 |
| 지사장사원명 | STRING | 50 |
| 보험사코드 | STRING | 10 |
| 본부코드 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사코드 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점코드 | STRING | 10 |
| 지점명 | STRING | 50 |
| 팀코드 | STRING | 10 |
| 팀명 | STRING | 50 |

### `ds_sample` (16 cols)

| Column | Type | Size |
|---|---|---|
| 예외처리구분 | STRING | 10 |
| 지사장사원코드 | STRING | 10 |
| 수금사원명 | STRING | 50 |
| 수금사원코드 | STRING | 10 |
| 지급액 | BIGDECIMAL | 20 |
| 공제액 | BIGDECIMAL | 20 |
| 과표여부 | STRING | 2 |
| 기지급공제여부 | STRING | 2 |
| 원천세공제여부 | STRING | 2 |
| 지급_공제항목 | STRING | 100 |
| 비고 | STRING | 300 |
| 해당사원직접반영 | STRING | 2 |
| 분담금반영여부 | STRING | 2 |
| 시책여부 | STRING | 2 |
| 증권번호 | STRING | 50 |
| 보험사명 | STRING | 50 |

### `ds_yn` (2 cols)

| Column | Type | Size |
|---|---|---|
| YN_NM | STRING | 256 |
| YN_CD | STRING | 256 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (27)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `stc_02`: 15
- `sta_collectSw`: 수금사원
- `stc_03`: 15
- `sta_procSw`: 처리사원
- `stc_04`: 15
- `stc_05`: 15
- `sta_insure`: 보험사
- `stc_10`: 15
- `stc_06`: 5
- `stc_07`: 15
- `sta_deduct`: 공제항목
- `stc_08`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `sta_procSw00`: 예외구분
- `stc_11`: 15
- `stc_12`: 15
- `stc_40`: 10
- `st_STitle`: 예외처리(수입)내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10

### Input Controls (8)
- **Edit** (5): edt_collectSw_cd, edt_collectSw_nm, edt_procSw_cd, edt_procSw_nm, Edit00
- **Combo** (2): cbo_insure, cbo_deduct
- **Radio** (1): Radio00

### Combo/Radio Options
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용
- **cbo_deduct** (Combo): - 전체 - | T=사용 | F=미사용
- **Radio00** (Radio): 수입=수입 | 지급=지급

### UI ↔ Dataset Bindings (8)
- `div_search.edt_collectSw_cd.value` ↔ `ds_input.수금사원코드`
- `div_search.edt_collectSw_nm.value` ↔ `ds_input.수금사원명`
- `div_search.edt_procSw_cd.value` ↔ `ds_input.처리사원코드`
- `div_search.edt_procSw_nm.value` ↔ `ds_input.처리사원명`
- `div_search.cbo_insure.value` ↔ `ds_input.보험사코드`
- `div_search.cbo_deduct.value` ↔ `ds_input.`
- `div_search.Edit00.value` ↔ `ds_input.공제구분`
- `div_search.Radio00.value` ↔ `ds_input.`

### Grid Columns

**`grd_list00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사장사원코드 | 지사장사원코드 |  |
| 2 | 수금사원명 | 수금사원명 |  |
| 3 | 수금사원코드 | 수금사원코드 |  |
| 4 | 지급액 | 지급액 |  |
| 5 | 공제액 | 공제액 |  |
| 6 | 과표여부(Y/N) | 과표여부 |  |
| 7 | 기지급공제여부(Y/N) | 기지급공제여부 |  |
| 8 | 원천세공제여부(Y/N) | 원천세공제여부 |  |
| 9 | 지급_공제항목 | 지급_공제항목 |  |
| 10 | 비고 | 비고 |  |
| 11 | 해당사원직접반영(Y/N) | 해당사원직접반영 |  |
| 12 | 분담금반영여부(Y/N) | 분담금반영여부 |  |
| 13 | 시책여부(Y/N) | 시책여부 |  |
| 14 | 증권번호 | 증권번호 |  |
| 15 | 보험사명 | 보험사명 |  |
|  | 예외구분 | 예외처리구분 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 예외구분 | 예외처리구분 |  |
| 2 | 지사장명 | 지사장사원명 |  |
| 4 | 수금사원명 | 수금사원명 |  |
| 6 | 지급액 | 지급액 |  |
| 7 | 공제액 | 공제액 |  |
| 8 | 과표여부 | 과표여부 |  |
| 9 | 기지급공제여부 | 기지급공제여부 |  |
| 10 | 원천세(기)공제여부 | 원천세공제여부 |  |
| 11 | 공제항목 | 지급_공제항목 |  |
| 12 | 비고 | 비고 |  |
| 13 | 해당사원직접반영 | 해당사원직접반영 |  |
| 14 | 분담금반영여부 | 분담금반영여부 |  |
| 15 | 시책여부 | 시책여부 |  |
| 16 | 증권번호 | 증권번호 |  |
| 17 | 보험사명 | 보험사명 |  |
| 18 | 본부명 | 본부명 |  |
| 19 | 지사명 | 지사명 |  |
| 20 | 지점명 | 지점명 |  |
| 21 | 팀명 | 팀 |  |
|  | 업적년월 | 업적년월 | yyyyMM |

### Buttons (13)
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_initProcSw`: **..** → `div_search_btn_initProcSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_uploadExcel`: **예외처리(수입) 엑셀자료 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **엑셀양식 다운로드** → `btn_downExcel_onclick`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_allDel`: **일괄삭제** → `btn_allDel_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[business]** `aData[0].code == '0000000007' && aData[1].code <> ''` → 전략파트는 지사를 전체로 해야합니다.
