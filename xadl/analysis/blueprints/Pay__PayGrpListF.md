# Pay\PayGrpListF.xfdl

## API Calls (2)

**1. line 123** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_in_tree
- outDatasets: ds_tree=ds_output

**2. line 204** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_in_tree` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 256 |
| sGbn | STRING | 256 |

### `ds_input` (12 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적시작년월 | STRING | 256 |
| 업적종료년월 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 센터코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 구분 | STRING | 256 |
| 권한 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 재직여부 | STRING | 256 |

### `ds_list` (22 cols)

| Column | Type | Size |
|---|---|---|
| IDX | INT | 11 |
| 업적년월 | STRING | 10 |
| 지급기준일 | STRING | 10 |
| 지급일자 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 신계약건수 | BIGDECIMAL | 20 |
| 신계약보험료 | BIGDECIMAL | 20 |
| 유지계약건수 | BIGDECIMAL | 20 |
| 유지계약보험료 | BIGDECIMAL | 20 |
| 해약건수 | BIGDECIMAL | 20 |
| 지급수수료 | BIGDECIMAL | 20 |
| 세전지급액 | BIGDECIMAL | 20 |
| 세금 | BIGDECIMAL | 20 |
| 실지급액 | BIGDECIMAL | 20 |
| 세후지급공제 | BIGDECIMAL | 20 |
| 당월환수액 | BIGDECIMAL | 20 |
| 당월미환수잔액 | BIGDECIMAL | 20 |
| 재직구분 | STRING | 10 |
| 기타공제세후_누적 | BIGDECIMAL | 20 |
| 사업단코드 | STRING | 10 |
| 직책명 | STRING | 153 |

### `ds_list_csv` (21 cols)

| Column | Type | Size |
|---|---|---|
| IDX | INT | 11 |
| 업적년월 | STRING | 10 |
| 지급기준일 | STRING | 10 |
| 지급일자 | STRING | 10 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 신계약건수 | BIGDECIMAL | 20 |
| 신계약보험료 | BIGDECIMAL | 20 |
| 유지계약건수 | BIGDECIMAL | 20 |
| 유지계약보험료 | BIGDECIMAL | 20 |
| 해약건수 | BIGDECIMAL | 20 |
| 지급수수료 | BIGDECIMAL | 20 |
| 세전지급액 | BIGDECIMAL | 20 |
| 세금 | BIGDECIMAL | 20 |
| 실지급액 | BIGDECIMAL | 20 |
| 세후지급공제 | BIGDECIMAL | 20 |
| 당월환수액 | BIGDECIMAL | 20 |
| 당월미환수잔액 | BIGDECIMAL | 20 |
| 재직구분 | STRING | 10 |
| 기타공제세후_누적 | BIGDECIMAL | 20 |
| 직책명 | STRING | 153 |

### `ds_tree` (7 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| NM_CODE | STRING | 40 |
| 퇴직색상 | STRING | 30 |

## UI Components

### Labels (16)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 업적년월
- `sta_sw`: 사원
- `stc_04`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 5
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `st_STitle00`: 조직

### Input Controls (4)
- **Edit** (2): edt_sw_cd, edt_sw_nm
- **CheckBox** (2): chk_jeGbn, chk_tree_YN

### UI ↔ Dataset Bindings (1)
- `div_search.edt_sw_cd.value` ↔ `ds_input.`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 직책명 |  |
| 3 | 재직 | 재직구분 |  |
| 4 | 신계약 | 신계약건수 |  |
| 4 | 건 | 신계약건수 |  |
| 5 | 월보험료 | 신계약보험료 |  |
| 6 | 유지계약 | 유지계약건수 |  |
| 6 | 건 | 유지계약건수 |  |
| 7 | 월보험료 | 유지계약보험료 |  |
| 8 |  | 해약건수 |  |
| 9 | 세전지급액 | 세전지급액 |  |
| 10 | 세금 | 세금 |  |
| 11 | 실지급 | 실지급액 |  |
| 12 | 세후지급공제 | 세후지급공제 |  |
| 13 | 당월환수액 | 당월환수액 |  |
| 14 | 환수잔액 | 당월미환수잔액 |  |
| 15 | 상세보기 | 상세보기 |  |
|  | 업적월 | 업적년월 | yyyy-MM |
|  | 해약 | 업적년월 | yyyy-MM |
|  | 건수 | 업적년월 | yyyy-MM |

**`exGrid00` (format=`f_mega_rich`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  | 사원코드 |  |
| 1 | 계약 | 사원코드 |  |
| 1 | 계약 | 사원코드 |  |
| 2 |  | 직책명 |  |
| 3 | 재직 | 재직구분 |  |
| 4 |  | 신계약건수 |  |
| 4 | 건 | 신계약건수 |  |
| 5 | 월보험료 | 신계약보험료 |  |
| 6 |  | 유지계약건수 |  |
| 6 | 건 | 유지계약건수 |  |
| 7 | 월보험료 | 유지계약보험료 |  |
| 8 |  | 세전지급액 |  |
| 9 |  | 세금 |  |
| 10 |  | 실지급액 |  |
| 11 | 세후지급공제 | 세후지급공제 |  |
| 12 | 당월환수액 | 당월환수액 |  |
| 13 | 환수잔액 | 당월미환수잔액 |  |
| 14 | 기타공제세후 
(누적) | 기타공제세후_누적 |  |
| 15 | 상세보기 | 상세보기 |  |
|  |  | 업적년월 | yyyy-MM |
|  | 업적월 | 업적년월 | yyyy-MM |
|  |  | 업적년월 | yyyy-MM |
|  | 사원코드 | 업적년월 | yyyy-MM |
|  |  | 업적년월 | yyyy-MM |
|  | 사원명 | 업적년월 | yyyy-MM |
|  |  | 업적년월 | yyyy-MM |
|  | 신 | 업적년월 | yyyy-MM |
|  | 유지 | 업적년월 | yyyy-MM |
|  | 세전지급액 | 업적년월 | yyyy-MM |
|  |  | 업적년월 | yyyy-MM |
|  | 세금 | 업적년월 | yyyy-MM |
|  |  | 업적년월 | yyyy-MM |
|  | 실지급액 | 업적년월 | yyyy-MM |
|  |  | 업적년월 | yyyy-MM |

### Buttons (9)
- `btn_initSw`: **..** → `div_search_btn_initSw_onclick`
- `Button03`: **CSV** → `div_search_Button03_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_expend`: **>** → `btn_expend_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
