# Contract\SalesRecord.xfdl

## API Calls (1)

**1. line 63** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 조회년월 | STRING | 6 |
| 마감기준 | STRING | 1 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |

### `ds_list` (33 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 팀 | STRING | 10 |
| 팀명 | STRING | 40 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 영업차월 | INT | 256 |
| met_건수 | BIGDECIMAL | 256 |
| met_MC | BIGDECIMAL | 256 |
| met_MIP | BIGDECIMAL | 256 |
| met_비월납 | BIGDECIMAL | 256 |
| met_일시납 | BIGDECIMAL | 256 |
| 타생보_건수 | BIGDECIMAL | 256 |
| 타생보_MC | BIGDECIMAL | 256 |
| 타생보_MIP | BIGDECIMAL | 256 |
| 타생보_비월납 | BIGDECIMAL | 256 |
| 타생보_일시납 | BIGDECIMAL | 256 |
| 생보_건수 | BIGDECIMAL | 256 |
| 생보_MC | BIGDECIMAL | 256 |
| 생보_MIP | BIGDECIMAL | 256 |
| 생보_비월납 | BIGDECIMAL | 256 |
| 생보_일시납 | BIGDECIMAL | 256 |
| 손보_건수 | BIGDECIMAL | 256 |
| 손보_MIP | BIGDECIMAL | 256 |
| 손보_비월납 | BIGDECIMAL | 256 |
| 손보_일시납 | BIGDECIMAL | 256 |
| 자동차_건수 | STRING | 256 |
| 자동차_보험료 | STRING | 256 |
| sup_본부 | STRING | 256 |
| sup_지점 | STRING | 256 |
| sup_팀 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (21)
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_ynRetire`: 조회년월
- `stc_18`: 20
- `stc_06`: 15
- `sta_type`: 마감기준
- `stc_14`: 15
- `stc_02`: 10
- `stc_03`: 15
- `sta_recruitFP`: 사원
- `stc_01`: 15
- `sta_ynRetire02`: 조회기준
- `stc_07`: 15
- `stc_04`: 15
- `st_STitle`: 월별 영업실적현황
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Input Controls (5)
- **Edit** (2): edt_sawon_cd, edt_sawon_nm
- **Combo** (1): cbo_type
- **Radio** (1): Radio00
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **Radio00** (Radio): A=본부별 | C=지점별 | D=팀별 | E=FP별

### UI ↔ Dataset Bindings (3)
- `div_search.cbo_type.value` ↔ `ds_input.마감기준`
- `div_search.edt_sawon_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_sawon_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | Mentor | 팀명 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 사원코드 | 사원코드 |  |
| 5 | 영업차월 | 영업차월 |  |
| 6 | 업적 및 성적 | met_건수 |  |
| 6 | MetLife | met_건수 |  |
| 6 | 건수 | met_건수 |  |
| 7 | MC | met_MC |  |
| 8 | MIP | met_MIP |  |
| 9 | 비월납 | met_비월납 |  |
| 10 | 일시납 | met_일시납 |  |
| 11 | 타 생보 | 타생보_건수 |  |
| 11 | 건수 | 타생보_건수 |  |
| 12 | MC | 타생보_MC |  |
| 13 | MIP | 타생보_MIP |  |
| 14 | 비월납 | 타생보_비월납 |  |
| 15 | 일시납 | 타생보_일시납 |  |
| 16 | 생보 합계 | 생보_건수 |  |
| 16 | 건수 | 생보_건수 |  |
| 17 | MC | 생보_MC |  |
| 18 | MIP | 생보_MIP |  |
| 19 | 비월납 | 생보_비월납 |  |
| 20 | 일시납 | 생보_일시납 |  |
| 21 | 손보 합계 | 손보_건수 |  |
| 21 | 건수 | 손보_건수 |  |
| 22 | MIP | 손보_MIP |  |
| 23 | 비월납 | 손보_비월납 |  |
| 24 | 일시납 | 손보_일시납 |  |
| 25 | 자동차 보험 | 자동차_건수 |  |
| 25 | 건수 | 자동차_건수 |  |
| 26 | 보험료 | 자동차_보험료 |  |
|  | 조직 | 본부명 |  |
|  | 본부 | 본부명 |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_initSawon`: **..** → `div_search_btn_sawonReset_onclick`
- `Button01`: **엑셀3** → `div_search_Button01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
