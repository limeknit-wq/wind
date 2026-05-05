# Statics\NewContractSalesQFP.xfdl

## API Calls (2)

**1. line 83** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 192** — callback: ``
- args: `구분=J2`
- outDatasets: ds_syAuth=ds_output

## DTOs (Datasets)

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작년월 | STRING | 256 |
| 종료년월 | STRING | 256 |
| 순위조건 | STRING | 256 |
| 직책코드 | STRING | 256 |
| 생손보 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_list` (18 cols)

| Column | Type | Size |
|---|---|---|
| 산출년도 | STRING | 256 |
| 산출월 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 직책명_new | STRING | 256 |
| 사원명 | STRING | 256 |
| 위촉차월수 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 건수 | STRING | 256 |
| MC | STRING | 256 |
| NMC | STRING | 256 |
| 신인C | STRING | 256 |
| 신인NC | STRING | 256 |
| 월납 | STRING | 256 |
| 비월납 | STRING | 256 |
| 일시납 | STRING | 256 |
| MC신인C | STRING | 256 |

### `ds_syAuth` (5 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (23)
- `stc_40`: 15
- `sta_unitGbn`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_18`: 20
- `stc_02`: 10
- `stc_03`: 15
- `stc_04`: 15
- `stc_05`: 15
- `sta_rankGbn`: 조회년월
- `sta_rankGbn00`: 직책
- `stc_06`: 15
- `sta_unitGbn01`: 보험사
- `stc_07`: 15
- `stc_08`: 15
- `stc_11`: 15
- `sta_FP00`: 사번
- `stc_12`: 15
- `st_STitle`: 성적(인별)
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 3

### Input Controls (4)
- **Edit** (2): edt_FPcd, edt_FPnm
- **Combo** (1): cbo_cdAuthority
- **Radio** (1): Radio00

### Combo/Radio Options
- **Radio00** (Radio): 전체 | L=생보 | N=손보

### UI ↔ Dataset Bindings (4)
- `div_search.Radio00.value` ↔ `ds_input.생손보`
- `div_search.cbo_cdAuthority.value` ↔ `ds_input.직책코드`
- `div_search.edt_FPcd.value` ↔ `ds_input.사원코드`
- `div_search.edt_FPnm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 월 | 산출월 |  |
| 2 | 본부명 | 본부명 |  |
| 3 | 지점명 | 지점명 |  |
| 4 | 직책 | 직책명_new |  |
| 5 | 사번 | 사원코드 |  |
| 6 | 이름 | 사원명 |  |
| 7 | 위촉차월 | 위촉차월수 |  |
| 8 | 건수 | 건수 |  |
| 9 | MC | MC |  |
| 10 | NMC | NMC |  |
| 11 | 신인C | 신인C |  |
| 12 | 신인NC | 신인NC |  |
| 13 | MC+신인C | MC신인C |  |
|  | 년 | 산출년도 |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_thisM`: **당월** → `div_search_btn_thisM_onclick`
- `btn_prevM`: **전월** → `div_search_btn_prevM_onclick`
- `btn_prev2M`: **전전월** → `div_search_btn_prev2M_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
