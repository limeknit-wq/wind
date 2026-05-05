# Pay\PayEtcDeduct_10.xfdl

## API Calls (6)

**1. line 103** — callback: `fn_after_getColumn`
- inDatasets: ds_input=ds_input
- outDatasets: ds_column=ds_output

**2. line 147** — callback: `fn_afterSearch_format`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 184** — callback: `fn_afterSave`
- args: `"업적년월="+sDate+" 항목구분="+sGbn`
- inDatasets: ds_in_delete=ds_in_delete, ds_input=ds_list:A

**4. line 229** — callback: `fn_afterBatch`
- inDatasets: ds_input=ds_input

**5. line 272** — callback: `fn_afterSave`
- args: `args`

**6. line 403** — callback: `fn_afterSave_close`
- args: `업적년월="+sDate+" 항목구분=예외처리_지급 마감구분=T`

## DTOs (Datasets)

### `ds_column` (1 cols)

| Column | Type | Size |
|---|---|---|
| 컬럼명 | STRING | 256 |

### `ds_excel` (42 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| Column0 | STRING | 256 |
| Column1 | STRING | 256 |
| Column2 | STRING | 256 |
| Column3 | STRING | 256 |
| Column4 | STRING | 256 |
| Column5 | STRING | 256 |
| Column6 | STRING | 256 |
| Column7 | STRING | 256 |
| Column8 | STRING | 256 |
| Column9 | STRING | 256 |
| Column10 | STRING | 256 |
| Column11 | STRING | 256 |
| Column12 | STRING | 256 |
| Column13 | STRING | 256 |
| Column14 | STRING | 256 |
| Column15 | STRING | 256 |
| Column16 | STRING | 256 |
| Column17 | STRING | 256 |
| Column18 | STRING | 256 |
| Column19 | STRING | 256 |
| Column20 | STRING | 256 |
| Column21 | STRING | 256 |
| Column22 | STRING | 256 |
| Column23 | STRING | 256 |
| Column24 | STRING | 256 |
| Column25 | STRING | 256 |
| Column26 | STRING | 256 |
| Column27 | STRING | 256 |
| Column28 | STRING | 256 |
| Column29 | STRING | 256 |
| Column30 | STRING | 256 |
| Column31 | STRING | 256 |
| Column32 | STRING | 256 |
| Column33 | STRING | 256 |
| Column34 | STRING | 256 |
| Column35 | STRING | 256 |
| Column36 | STRING | 256 |
| Column37 | STRING | 256 |
| Column38 | STRING | 256 |
| Column39 | STRING | 256 |
| Column40 | STRING | 256 |

### `ds_in_delete` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 작업구분 | STRING | 256 |

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 업적년월 | STRING | 6 |
| 사원코드 | STRING | 10 |
| 항목구분 | STRING | 256 |
| 직급 | STRING | 256 |
| 재직여부 | STRING | 10 |
| 사원명 | STRING | 256 |
| 지급대상 | STRING | 10 |
| 구분 | STRING | 10 |
| 작업구분 | STRING | 10 |

### `ds_lastDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종작업일자 | STRING | 256 |

### `ds_lastDateList` (3 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 최종작업일자 | STRING | 256 |

### `ds_list` (43 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| Column0 | STRING | 256 |
| Column1 | STRING | 256 |
| Column2 | STRING | 256 |
| Column3 | STRING | 256 |
| Column4 | STRING | 256 |
| Column5 | STRING | 256 |
| Column6 | STRING | 256 |
| Column7 | STRING | 256 |
| Column8 | STRING | 256 |
| Column9 | STRING | 256 |
| Column10 | STRING | 256 |
| Column11 | STRING | 256 |
| Column12 | STRING | 256 |
| Column13 | STRING | 256 |
| Column14 | STRING | 256 |
| Column15 | STRING | 256 |
| Column16 | STRING | 256 |
| Column17 | STRING | 256 |
| Column18 | STRING | 256 |
| Column19 | STRING | 256 |
| Column20 | STRING | 256 |
| Column21 | STRING | 256 |
| Column22 | STRING | 256 |
| Column23 | STRING | 256 |
| Column24 | STRING | 256 |
| Column25 | STRING | 256 |
| Column26 | STRING | 256 |
| Column27 | STRING | 256 |
| Column28 | STRING | 256 |
| Column29 | STRING | 256 |
| Column30 | STRING | 256 |
| Column31 | STRING | 256 |
| Column32 | STRING | 256 |
| Column33 | STRING | 256 |
| Column34 | STRING | 256 |
| Column35 | STRING | 256 |
| Column36 | STRING | 256 |
| Column37 | STRING | 256 |
| Column38 | STRING | 256 |
| Column39 | STRING | 256 |
| Column40 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (20)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `sta_insure`: 항목구분
- `stc_05`: 15
- `stc_08`: 5
- `stc_00`: 15
- `sta_dept`: 조직
- `sta_collectFP`: 사원
- `stc_22`: 15
- `stc_03`: 15
- `sta_monthCal`: 지급년월
- `stc_06`: 15
- `stc_01`: 15
- `stc_40`: 15
- `sta_caseGbn`: 퇴직여부
- `sta_lastDate`: 직급
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3
- `stc_01`: 15

### Input Controls (6)
- **Edit** (2): edt_collectFP_cd, edt_collectFP_nm
- **Combo** (2): cbo_gbn, cbo_job
- **Radio** (1): rdo_caseGbn
- **CheckBox** (1): chk_pay

### Combo/Radio Options
- **rdo_caseGbn** (Radio): 전체 | 재직=재직 | 퇴직=퇴직

### UI ↔ Dataset Bindings (5)
- `div_search.edt_collectFP_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_collectFP_nm.value` ↔ `ds_input.사원명`
- `div_search.cbo_gbn.value` ↔ `ds_input.항목구분`
- `chk_pay.value` ↔ `ds_input.지급대상`
- `cbo_job.value` ↔ `ds_input.직급`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | Column0 | Column0 |  |
| 3 | Column1 | Column1 |  |
| 4 | Column2 | Column2 |  |
| 5 | Column3 | Column3 |  |
| 6 | Column4 | Column4 |  |
| 7 | Column5 | Column5 |  |
| 8 | Column6 | Column6 |  |
| 9 | Column7 | Column7 |  |
| 10 | Column8 | Column8 |  |
| 11 | Column9 | Column9 |  |
| 12 | Column10 | Column10 |  |
| 13 | Column11 | Column11 |  |
| 14 | Column12 | Column12 |  |
| 15 | Column13 | Column13 |  |
| 16 | Column14 | Column14 |  |
| 17 | Column15 | Column15 |  |
| 18 | Column16 | Column16 |  |
| 19 | Column17 | Column17 |  |
| 20 | Column18 | Column18 |  |
| 21 | Column19 | Column19 |  |
| 22 | Column20 | Column20 |  |
| 23 | Column21 | Column21 |  |
| 24 | Column22 | Column22 |  |
| 25 | Column23 | Column23 |  |
| 26 | Column24 | Column24 |  |
| 27 | Column25 | Column25 |  |
| 28 | Column26 | Column26 |  |
| 29 | Column27 | Column27 |  |
| 30 | Column28 | Column28 |  |
| 31 | Column29 | Column29 |  |
| 32 | Column30 | Column30 |  |
| 33 | Column31 | Column31 |  |
| 34 | Column32 | Column32 |  |
| 35 | Column33 | Column33 |  |
| 36 | Column34 | Column34 |  |
| 37 | Column35 | Column35 |  |
| 38 | Column36 | Column36 |  |
| 39 | Column37 | Column37 |  |
| 40 | Column38 | Column38 |  |
| 41 | Column39 | Column39 |  |
| 42 | Column40 | Column40 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (16)
- `btn_initCollectFP`: **..** → `div_search_btn_initCollectFP_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_03`: **지급예외처리마감** → `btn_03_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_05`: **지급 수수료 집계** → `div_search_btn_01_onclick`
- `btn_reset`: **리셋** → `btn_reset_onclick`
- `btn_downExcel`: **엑셀양식 다운로드** → `btn_downExcel_onclick`
- `btn_uploadExcel`: **[예외처리] 엑셀자료 업로드** → `fn_uploadExcel`
- `btn_06`: **관리자 승인** → `fn_confirm`
- `btn_07`: **관리자 취소** → `fn_confirm`

### Popups (1)
- `pdp_commonBtn`: url=``
