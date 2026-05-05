# Contract\NewReceiptionData.xfdl

## API Calls (1)

**1. line 120** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_output", ds_maxDate=ds_outputDate"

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

### `ds_gds_UserInfo` (13 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 100 |
| 사원명 | STRING | 100 |
| 권한 | STRING | 100 |
| 본부코드 | STRING | 100 |
| 본부명 | STRING | 256 |
| 지사코드 | STRING | 100 |
| 지사명 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 지점명 | STRING | 100 |
| 팀코드 | STRING | 256 |
| 팀명 | STRING | 100 |
| 버전 | STRING | 100 |
| 디비 | STRING | 256 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 256 |
| NM_EMP | STRING | 256 |

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| GBN | STRING | 256 |
| 점포코드 | STRING | 256 |
| 접수상태 | STRING | 256 |
| 계약시작일 | STRING | 256 |
| 계약종료일 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 업적년월 | STRING | 256 |
| 차량번호 | STRING | 256 |

### `ds_maxDate` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종작업일시 | STRING | 256 |

### `ds_schInsure` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_tab00` (35 cols)

| Column | Type | Size |
|---|---|---|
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

### `ds_tab01` (37 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 본부 | STRING | 256 |
| 지사 | STRING | 256 |
| 지점 | STRING | 256 |
| 팀 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험시작일자 | STRING | 256 |
| 보험종료일자 | STRING | 256 |
| 영수일자 | STRING | 256 |
| 보험종목명 | STRING | 256 |
| 물건구분명 | STRING | 256 |
| 피보험자명 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 초회보험료 | STRING | 256 |
| 보험료 | STRING | 256 |
| 배서구분명 | STRING | 256 |
| 계약상태명 | STRING | 256 |
| 배서구분코드 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입회차 | STRING | 256 |
| 순서3 | STRING | 256 |
| 순서4 | STRING | 256 |
| 건수 | STRING | 256 |
| sup_본부 | STRING | 1 |
| sup_지사 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_팀 | STRING | 1 |

### `ds_tab02` (30 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 단축본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 본부 | STRING | 256 |
| 지사 | STRING | 256 |
| 지점 | STRING | 256 |
| 팀 | STRING | 256 |
| 접수상태 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 영수보험료 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 영수일자 | STRING | 256 |
| 계약자명 | STRING | 256 |
| 상품명 | STRING | 256 |
| 보종코드 | STRING | 256 |
| 보종명 | STRING | 256 |
| 순서3 | STRING | 256 |
| 순서4 | STRING | 256 |
| 건수 | STRING | 256 |
| sup_본부 | STRING | 1 |
| sup_지사 | STRING | 1 |
| sup_지점 | STRING | 1 |
| sup_팀 | STRING | 1 |

### `ds_tab03` (35 cols)

| Column | Type | Size |
|---|---|---|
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

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (35)
- `stc_40`: 10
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
- `sta_ynRetire04`: 자동차(업적월)
- `stc_16`: 15
- `stc_17`: 15
- `sta_ynRetire05`: 차량번호
- `stc_19`: 15
- `stc_20`: 15
- `sta_ynRetire06`: 피보험자
- `stc_21`: 15
- `Static00`: 최종작업일시:

### Input Controls (9)
- **Edit** (5): edt_FPcd, edt_FPnm, Edit00, Edit01, Edit00
- **Combo** (2): cbo_Insure, cbo_type
- **Radio** (1): Radio00
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **cbo_type** (Combo): 접수 | 정산=정산 | 접수=미정산
- **Radio00** (Radio): B=본부 | D=지점 | E=FC

### UI ↔ Dataset Bindings (7)
- `div_search.edt_FPnm.value` ↔ `ds_info.NM_EMP`
- `div_search.edt_FPcd.value` ↔ `ds_info.NO_EMP`
- `Edit00.value` ↔ `ds_maxDate.최종작업일시`
- `div_search.Edit01.value` ↔ `ds_input.피보험자`
- `div_search.cbo_Insure.value` ↔ `ds_input.보험사코드`
- `div_search.cbo_type.value` ↔ `ds_input.접수상태`
- `div_search.Edit00.value` ↔ `ds_input.차량번호`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 조직 | 지사명 |  |
| 1 | 본부 | 지사명 |  |
| 1 | 조직 | 지사명 |  |
| 1 | 본부 | 지사명 |  |
| 1 | 조직구분 | 지사명 |  |
| 1 | 본부 | 지사명 |  |
| 1 | 조직구분 | 지사명 |  |
| 1 | 본부 | 지사명 |  |
| 2 | 지점 | 지점명 |  |
| 2 | 지사 | 지점명 |  |
| 2 | 지사 | 지점명 |  |
| 2 | 지사 | 지점명 |  |
| 3 | FP코드 | 팀명 |  |
| 3 | 지점 | 팀명 |  |
| 3 | 지점 | 팀명 |  |
| 3 | 지점 | 팀명 |  |
| 4 | FP명 | 사원코드 |  |
| 4 | FC코드 | 사원코드 |  |
| 4 | FC코드 | 사원코드 |  |
| 4 | FC코드 | 사원코드 |  |
| 5 | 건수 | 사원명 |  |
| 5 | FC명 | 사원명 |  |
| 5 | FC명 | 사원명 |  |
| 5 | FC명 | 사원명 |  |
| 6 | 보험사 | 건수 |  |
| 6 | 건수(조직) | 건수 |  |
| 6 | 건수 | 건수 |  |
| 6 | 건수 | 건수 |  |
| 7 | 보험종류 | 보험사명 |  |
| 7 | 보험사 | 보험사명 |  |
| 7 | 보험사 | 보험사명 |  |
| 7 | 보험사 | 보험사명 |  |
| 8 | 상품명 | 증권번호 |  |
| 8 | 보험종류 | 증권번호 |  |
| 8 | 보험종류 | 증권번호 |  |
| 8 | 증권번호 | 증권번호 |  |
| 9 | 증권번호 | 차량번호 |  |
| 9 | 상품명 | 차량번호 |  |
| 9 | 상품명 | 차량번호 |  |
| 9 | 차량번호 | 차량번호 |  |
| 10 | 계약일자 | 보험종목명 |  |
| 10 | 증권번호 | 보험종목명 |  |
| 10 | 증권번호 | 보험종목명 |  |
| 10 | 보험종목 | 보험종목명 |  |
| 11 | 계약자 | 계약일자 |  |
| 11 | 계약일자 | 계약일자 |  |
| 11 | 계약일자 | 계약일자 |  |
| 11 | 계약일자 | 계약일자 |  |
| 12 | 피보험자 | 피보험자명 |  |
| 12 | 계약자 | 피보험자명 |  |
| 12 | 영수일자 | 피보험자명 |  |
| 12 | 피보험자명 | 피보험자명 |  |
| 13 | 납기 | 계약자명 |  |
| 13 | 피보험자 | 계약자명 |  |
| 13 | 계약자 | 계약자명 |  |
| 13 | 계약자명 | 계약자명 |  |
| 14 | 보험료 | 보험시작일자 |  |
| 14 | 납기(납방) | 보험시작일자 |  |
| 14 | 보험료 | 보험시작일자 |  |
| 14 | 보험기간 | 보험시작일자 |  |
| 14 | 보험시기 | 보험시작일자 |  |
| 15 | MIP | 보험종료일자 |  |
| 15 | 보험료 | 보험종료일자 |  |
| 15 | 보험종기 | 보험종료일자 |  |
| 16 | MC | 보험료 |  |
| 16 | MIP | 보험료 |  |
| 16 | 보험료 | 보험료 |  |
| 17 | NMC | 물건구분명 |  |
| 17 | MC | 물건구분명 |  |
| 17 | 물건구분 | 물건구분명 |  |
| 18 | NMC | 영수일자 |  |
| 18 | 영수일자 | 영수일자 |  |
| 19 | 납입방법 | 납입방법 |  |
| 20 | 납입회차 | 납입회차 |  |
|  | No |  |  |
|  | No |  |  |
|  | No |  |  |
|  | No |  |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initFP`: **..** → `div_search_btn_initFP_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
