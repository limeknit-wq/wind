# Contract\NewReceiptionCalcLowData.xfdl

## API Calls (1)

**1. line 153** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_output", ds_maxDate=ds_outputDate"

## DTOs (Datasets)

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 256 |
| NM_EMP | STRING | 256 |

### `ds_input` (11 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| GBN | STRING | 256 |
| 점포코드 | STRING | 256 |
| 접수상태 | STRING | 256 |
| 계약시작일 | STRING | 256 |
| 계약종료일 | STRING | 256 |
| 보험사구분 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 계약자 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 차량번호 | STRING | 256 |

### `ds_maxDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종작업일시 | STRING | 256 |

### `ds_tab00` (38 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 50 |
| 단축본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 본부 | STRING | 10 |
| 지사 | STRING | 10 |
| 지점 | STRING | 10 |
| 팀 | STRING | 10 |
| 접수상태 | STRING | 50 |
| 보험사코드 | STRING | 50 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 50 |
| 사용인코드 | STRING | 50 |
| 사원코드 | STRING | 50 |
| 사원명 | STRING | 50 |
| 영수보험료 | BIGDECIMAL | 20 |
| 월납P | BIGDECIMAL | 20 |
| 월납환산P | BIGDECIMAL | 20 |
| 환산성적 | BIGDECIMAL | 20 |
| MC | BIGDECIMAL | 256 |
| K성적 | BIGDECIMAL | 37 |
| 계약일자 | STRING | 50 |
| 계약자명 | STRING | 30 |
| 주피보험자 | STRING | 50 |
| 상품명 | STRING | 100 |
| 보종코드 | STRING | 10 |
| 납입주기 | STRING | 10 |
| 보종명 | STRING | 40 |
| 순서3 | BIGDECIMAL | 20 |
| 순서4 | BIGDECIMAL | 256 |
| 건수 | INT | 256 |
| sup_사업단 | STRING | 1 |
| sup_본부 | STRING | 1 |
| sup_지사 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_팀 | STRING | 1 |

### `ds_tab01` (38 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 50 |
| 본부명 | STRING | 50 |
| 단축본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 본부 | STRING | 10 |
| 지사 | STRING | 10 |
| 지점 | STRING | 10 |
| 팀 | STRING | 10 |
| 접수상태 | STRING | 50 |
| 보험사코드 | STRING | 50 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 50 |
| 사용인코드 | STRING | 50 |
| 사원코드 | STRING | 50 |
| 사원명 | STRING | 50 |
| 영수보험료 | BIGDECIMAL | 20 |
| 월납P | BIGDECIMAL | 20 |
| 월납환산P | BIGDECIMAL | 20 |
| 환산성적 | BIGDECIMAL | 20 |
| MC | BIGDECIMAL | 256 |
| K성적 | BIGDECIMAL | 37 |
| 계약일자 | STRING | 50 |
| 계약자명 | STRING | 30 |
| 주피보험자 | STRING | 50 |
| 상품명 | STRING | 100 |
| 보종코드 | STRING | 10 |
| 납입주기 | STRING | 10 |
| 보종명 | STRING | 40 |
| 순서3 | BIGDECIMAL | 20 |
| 순서4 | BIGDECIMAL | 256 |
| 건수 | INT | 256 |
| sup_본부 | STRING | 1 |
| sup_지사 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_팀 | STRING | 1 |
| sup_사업단 | STRING | 1 |

### `ds_tab02` (38 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 50 |
| 본부명 | STRING | 50 |
| 단축본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 본부 | STRING | 10 |
| 지사 | STRING | 10 |
| 지점 | STRING | 10 |
| 팀 | STRING | 10 |
| 접수상태 | STRING | 50 |
| 보험사코드 | STRING | 50 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 50 |
| 사용인코드 | STRING | 50 |
| 사원코드 | STRING | 50 |
| 사원명 | STRING | 50 |
| 영수보험료 | BIGDECIMAL | 20 |
| 월납P | BIGDECIMAL | 20 |
| 월납환산P | BIGDECIMAL | 20 |
| 환산성적 | BIGDECIMAL | 20 |
| MC | BIGDECIMAL | 256 |
| K성적 | BIGDECIMAL | 37 |
| 계약일자 | STRING | 50 |
| 계약자명 | STRING | 30 |
| 주피보험자 | STRING | 50 |
| 상품명 | STRING | 100 |
| 보종코드 | STRING | 10 |
| 납입주기 | STRING | 10 |
| 보종명 | STRING | 40 |
| 순서3 | BIGDECIMAL | 20 |
| 순서4 | BIGDECIMAL | 256 |
| 건수 | INT | 256 |
| sup_본부 | STRING | 1 |
| sup_지사 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_팀 | STRING | 1 |
| sup_사업 | STRING | 1 |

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

### Labels (30)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_ynRetire`: 계약일자
- `stc_10`: 15
- `stc_18`: 20
- `stc_01`: 5
- `sta_ynRetire00`: 보험사
- `stc_03`: 15
- `stc_04`: 15
- `stc_06`: 15
- `sta_ynRetire02`: 조회기준
- `stc_07`: 15
- `stc_12`: 5
- `stc_08`: 15
- `sta_FP`: 모집인(FP)
- `stc_11`: 20
- `stc_02`: 15
- `sta_type`: 실적기준
- `stc_14`: 15
- `stc_13`: 15
- `stc_16`: 15
- `stc_17`: 15
- `sta_ynRetire06`: 계약자
- `Static00`: 최종작업일시:

### Input Controls (8)
- **Edit** (4): edt_FPcd, edt_FPnm, Edit01, Edit00
- **Combo** (2): cbo_Insure, cbo_type
- **Radio** (1): Radio00
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **cbo_type** (Combo): 접수=접수 | 정산=정산
- **Radio00** (Radio): A=사업단 | C=본부 | D=지점 | E=FP

### UI ↔ Dataset Bindings (6)
- `div_search.edt_FPnm.value` ↔ `ds_info.NM_EMP`
- `div_search.edt_FPcd.value` ↔ `ds_info.NO_EMP`
- `Edit00.value` ↔ `ds_maxDate.최종작업일시`
- `div_search.Edit01.value` ↔ `ds_input.피보험자`
- `div_search.cbo_Insure.value` ↔ `ds_input.보험사코드`
- `div_search.cbo_type.value` ↔ `ds_input.접수상태`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 조직구분 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 1 | 조직구분 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 1 | 조직구분 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 단축본부명 |  |
| 2 | 본부 | 단축본부명 |  |
| 2 | 본부 | 단축본부명 |  |
| 3 | 지점 | 지점명 |  |
| 3 | 지점 | 지점명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 보험사 | 보험사명 |  |
| 4 | 보험사 | 보험사명 |  |
| 4 | 보험사 | 보험사명 |  |
| 5 | 증권번호 | 증권번호 |  |
| 5 | 증권번호 | 증권번호 |  |
| 5 | 증권번호 | 증권번호 |  |
| 6 | 모집인 | 사용인코드 |  |
| 6 | FC코드 | 사용인코드 |  |
| 6 | 모집인 | 사용인코드 |  |
| 6 | FP코드 | 사용인코드 |  |
| 6 | 모집인 | 사용인코드 |  |
| 6 | FP코드 | 사용인코드 |  |
| 7 | 사번 | 사원코드 |  |
| 7 | 사번 | 사원코드 |  |
| 7 | 사번 | 사원코드 |  |
| 8 | 성명 | 사원명 |  |
| 8 | 성명 | 사원명 |  |
| 8 | 성명 | 사원명 |  |
| 9 | 건수 | 건수 |  |
| 9 | 건수 | 건수 |  |
| 9 | 건수 | 건수 |  |
| 10 | 초회보험료 | 영수보험료 |  |
| 10 | 초회보험료 | 영수보험료 |  |
| 10 | 초회보험료 | 영수보험료 |  |
| 11 | MIP | 월납P |  |
| 11 | MIP | 월납P |  |
| 11 | MIP | 월납P |  |
| 12 | 계약일자 | 계약일자 |  |
| 12 | 계약일자 | 계약일자 |  |
| 12 | 계약일자 | 계약일자 |  |
| 13 | 계약자 | 계약자명 |  |
| 13 | 계약자 | 계약자명 |  |
| 13 | 계약자 | 계약자명 |  |
| 14 | 주피보험자 | 주피보험자 |  |
| 14 | 주피보험자 | 주피보험자 |  |
| 14 | 주피보험자 | 주피보험자 |  |
| 15 | 상품명 | 상품명 |  |
| 15 | 상품명 | 상품명 |  |
| 15 | 상품명 | 상품명 |  |
| 16 | 보종 | 보종명 |  |
| 16 | 보종 | 보종명 |  |
| 16 | 보종 | 보종명 |  |
| 17 | 납방 | 납입주기 |  |
| 17 | 납방 | 납입주기 |  |
| 17 | 납방 | 납입주기 |  |
|  | No |  |  |
|  | No |  |  |
|  | No |  |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **..** → `div_search_Button00_onclick`
- `Button01`: **엑셀2** → `div_search_Button01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
