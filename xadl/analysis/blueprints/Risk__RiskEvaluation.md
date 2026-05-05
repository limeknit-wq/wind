# Risk\RiskEvaluation.xfdl

## API Calls (1)

**1. line 89** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_YnCd` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 10 |
| 코드명 | STRING | 10 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 기준년월 | STRING | 16 |
| 사원코드 | STRING | 20 |
| 사원명 | STRING | 20 |

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 20 |
| 사원명 | STRING | 8 |
| 직책 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 10 |
| 검색월4MC | STRING | 30 |
| 검색월3MC | STRING | 100 |
| 검색월2MC | STRING | 100 |
| 검색월1MC | STRING | 8 |
| MC합 | STRING | 8 |
| 이행보증합 | STRING | 50 |
| 적립합 | STRING | 1 |
| 리스크평가액 | STRING | 200 |
| 증액금액 | STRING | 8 |
| 분급여부 | STRING | 256 |

## UI Components

### Labels (17)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_04`: 10
- `sta_FP`: 사원
- `stc_05`: 15
- `stc_08`: 15
- `stc_02`: 15
- `stc_10`: 15
- `sta_riceiveDT`: 검색년월
- `stc_01`: 15
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `st_STitle`: 리스크평가

### Input Controls (2)
- **Edit** (2): edt_FPnm, edt_FPcd

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd.value` ↔ `ds_info.사원코드`
- `div_search.edt_FPnm.value` ↔ `ds_info.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점명 | 지점명 |  |
| 2 | 팀명 | 팀명 |  |
| 3 | 사원코드 | 사원코드 |  |
| 4 | 사원명 | 사원명 |  |
| 5 | 직책 | 직책 |  |
| 6 | 분급여부 | 분급여부 |  |
| 7 | 검색월-4MC | 검색월4MC |  |
| 8 | 검색월-3MC | 검색월3MC |  |
| 9 | 검색월-2MC | 검색월2MC |  |
| 10 | 검색월-1MC | 검색월1MC |  |
| 11 | MC합 | MC합 |  |
| 12 | 이행보증합 | 이행보증합 |  |
| 13 | 적립합 | 적립합 |  |
| 14 | 리스크평가액 | 리스크평가액 |  |
| 15 | 증액금액 | 증액금액 |  |
|  | 사원정보 | 본부명 |  |
|  | 본부명 | 본부명 |  |

### Buttons (9)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
