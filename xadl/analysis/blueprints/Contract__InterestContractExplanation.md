# Contract\InterestContractExplanation.xfdl

## API Calls (2)

**1. line 115** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_list"

**2. line 152** — callback: `fn_afterSave`
- args: `fv_commArg`
- inDatasets: ds_input="

## DTOs (Datasets)

### `ds_appState` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 소명등록점포코드 | STRING | 256 |
| CD_DEPT01 | STRING | 256 |
| CD_DEPT02 | STRING | 256 |
| CD_DEPT03 | STRING | 256 |
| CD_DEPT04 | STRING | 256 |
| 소명등록사원코드 | STRING | 256 |
| 소명등록사원명 | STRING | 256 |
| 소명등록시작일자 | STRING | 256 |
| 소명등록종료일자 | STRING | 256 |
| 본부장승인상태 | STRING | 256 |

### `ds_list` (31 cols)

| Column | Type | Size |
|---|---|---|
| 소명등록일자 | STRING | 256 |
| 소명등록점포코드 | STRING | 256 |
| 소명등록사원코드 | STRING | 256 |
| 소명등록사원명 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 피보험자명 | STRING | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 상품명 | STRING | 256 |
| 납기 | STRING | 256 |
| 모집사원코드 | STRING | 256 |
| 모집사원명 | STRING | 256 |
| 계약체결과정 | STRING | 256 |
| 계약유지능력 | STRING | 256 |
| 모집자관련사항 | STRING | 256 |
| 지사장승인사원코드 | STRING | 256 |
| 지사장승인사원명 | STRING | 256 |
| 지사장승인일자 | STRING | 256 |
| 지사장승인상태 | STRING | 256 |
| 본부장승인사원코드 | STRING | 256 |
| 본부장승인사원명 | STRING | 256 |
| 본부장승인일자 | STRING | 256 |
| 본부장승인상태 | STRING | 256 |
| 논리삭제여부 | STRING | 256 |
| 체크 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (21)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `sta_appGbn`: 승인여부
- `stc_05`: 15
- `stc_08`: 5
- `stc_00`: 15
- `sta_appGbn00`: 조직
- `sta_regFP`: 등록인(FP)
- `stc_01`: 15
- `stc_22`: 15
- `stc_02`: 15
- `sta_regFP00`: 등록일자
- `stc_03`: 15
- `stc_exp_f01`: 계약 체결 과정
- `stc_exp_f02`: 계약자의 계약 유지 능력
- `stc_exp_f03`: 모집자 관련 사항
- `stc_00`: 10
- `st_STitle`: 조회건수
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (6)
- **Edit** (2): edt_regFP_cd, edt_regFP_nm
- **Combo** (1): cbo_appGbn
- **TextArea** (3): ta_exp_f01, ta_exp_f02, exp_f03

### Combo/Radio Options
- **cbo_appGbn** (Combo): - 전체 - | F=미승인 | T=승인 | C=반려

### UI ↔ Dataset Bindings (6)
- `div_search.edt_regFP_cd.value` ↔ `ds_input.소명등록사원코드`
- `div_search.edt_regFP_nm.value` ↔ `ds_input.소명등록사원명`
- `div_search.cbo_appGbn.value` ↔ `ds_input.본부장승인상태`
- `Div00.ta_exp_f01.value` ↔ `ds_list.계약체결과정`
- `Div00.ta_exp_f02.value` ↔ `ds_list.계약유지능력`
- `Div00.exp_f03.value` ↔ `ds_list.모집자관련사항`

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 등록일자 | 소명등록일자 |  |
| 2 | 등록자 | 소명등록사원코드 |  |
| 2 | 사원코드 | 소명등록사원코드 |  |
| 3 | 사원명 | 소명등록사원명 |  |
| 4 | 본부 | 본부명 |  |
| 5 | 지사 | 지사명 |  |
| 6 | 지점 | 지점명 |  |
| 7 | 계약사항 | 보험사명 |  |
| 7 | 보험사명 | 보험사명 |  |
| 8 | 증권번호 | 증권번호 |  |
| 9 | 계약자명 | 계약자명 |  |
| 10 | 피보험자명 | 피보험자명 |  |
| 11 | 보험료 | 보험료 |  |
| 12 | 상품명 | 상품명 |  |
| 13 | 납기 | 납기 |  |
| 14 | 모집사원코드 | 모집사원코드 |  |
| 15 | 모집사원명 | 모집사원명 |  |
| 16 | 지사장 확인 | 지사장승인사원코드 |  |
| 16 | 사원코드 | 지사장승인사원코드 |  |
| 17 | 사원명 | 지사장승인사원명 |  |
| 18 | 승인일자 | 지사장승인일자 |  |
| 19 | 승인상태 | 지사장승인상태 |  |
| 20 | 본부장 확인 | 본부장승인사원코드 |  |
| 20 | 사원코드 | 본부장승인사원코드 |  |
| 21 | 사원명 | 본부장승인사원명 |  |
| 22 | 승인일자 | 본부장승인일자 |  |
| 23 | 승인상태 | 본부장승인상태 |  |
|  |  | 체크 |  |

### Buttons (9)
- `btn_initRegFP`: **..** → `div_search_btn_initRegFP_onclick`
- `btn_del`: **체크삭제** → `Div01_btn_del_onclick`
- `btn_addOpt`: **행추가** → `Div01_btn_addOpt_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
