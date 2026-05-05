# Account\PayEtcDeduct.xfdl

## API Calls (5)

**1. line 105** — callback: `fn_after_getColumn`
- args: `구분=C`
- inDatasets: ds_input=ds_input
- outDatasets: ds_column=ds_output

**2. line 148** — callback: `fn_afterSearch_format`
- args: `"구분=S 항목구분="+sGbn`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 189** — callback: `fn_afterSave`
- args: `"업적년월="+sDate+" 항목구분="+sGbn`
- inDatasets: ds_input=ds_list:U

**4. line 234** — callback: `fn_afterBatch`
- inDatasets: ds_input=ds_input

**5. line 368** — callback: `fn_afterSave_close`
- args: `업적년월="+sDate+" 항목구분=예외처리_지급 마감구분=T`

## DTOs (Datasets)

### `ds_column` (1 cols)

| Column | Type | Size |
|---|---|---|
| 컬럼명 | STRING | 256 |

### `ds_input` (8 cols) ★ used in transaction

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

### `ds_list` (46 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 256 |
| 지사 | STRING | 256 |
| 지점 | STRING | 256 |
| 사원명 | STRING | 256 |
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

### `ds_list2` (27 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 최종등록일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 납입구분 | STRING | 256 |
| 납입구분명 | STRING | 256 |
| 책임건 | STRING | 256 |
| 보험료 | STRING | 256 |
| 책임보험료 | STRING | 256 |
| 전월입금일자 | STRING | 256 |
| 전월입금보험료 | STRING | 256 |
| 당월입금일자 | STRING | 256 |
| 당월입금보험료 | STRING | 256 |
| 당월누적입금액 | STRING | 256 |
| 수금상태 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 계약자연락처 | STRING | 256 |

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
- `sta_monthCal`: 업적년월
- `stc_04`: 5
- `stc_06`: 15
- `sta_caseGbn`: 퇴직여부
- `sta_lastDate`: 직급
- `stc_10`: 15
- `stc_11`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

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
- `div_search.cbo_job.value` ↔ `ds_input.직급`
- `div_search.chk_pay.value` ↔ `ds_input.지급대상`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사 | 지사 |  |
| 2 | 지점 | 지점 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 6 | Column0 | Column0 |  |
| 7 | Column1 | Column1 |  |
| 8 | Column2 | Column2 |  |
| 9 | Column3 | Column3 |  |
| 10 | Column4 | Column4 |  |
| 11 | Column5 | Column5 |  |
| 12 | Column6 | Column6 |  |
| 13 | Column7 | Column7 |  |
| 14 | Column8 | Column8 |  |
| 15 | Column9 | Column9 |  |
| 16 | Column10 | Column10 |  |
| 17 | Column11 | Column11 |  |
| 18 | Column12 | Column12 |  |
| 19 | Column13 | Column13 |  |
| 20 | Column14 | Column14 |  |
| 21 | Column15 | Column15 |  |
| 22 | Column16 | Column16 |  |
| 23 | Column17 | Column17 |  |
| 24 | Column18 | Column18 |  |
| 25 | Column19 | Column19 |  |
| 26 | Column20 | Column20 |  |
| 27 | Column21 | Column21 |  |
| 28 | Column22 | Column22 |  |
| 29 | Column23 | Column23 |  |
| 30 | Column24 | Column24 |  |
| 31 | Column25 | Column25 |  |
| 32 | Column26 | Column26 |  |
| 33 | Column27 | Column27 |  |
| 34 | Column28 | Column28 |  |
| 35 | Column29 | Column29 |  |
| 36 | Column30 | Column30 |  |
| 37 | Column31 | Column31 |  |
| 38 | Column32 | Column32 |  |
| 39 | Column33 | Column33 |  |
| 40 | Column34 | Column34 |  |
| 41 | Column35 | Column35 |  |
| 42 | Column36 | Column36 |  |
| 43 | Column37 | Column37 |  |
| 44 | Column38 | Column38 |  |
| 45 | Column39 | Column39 |  |
| 46 | Column40 | Column40 |  |
|  | 본부 | 본부 |  |

### Buttons (12)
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

### Popups (1)
- `pdp_commonBtn`: url=``
