# Pay\PayMbrCmListF.xfdl

## API Calls (1)

**1. line 64** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 10 |
| 사업단코드 | STRING | 15 |
| 본부코드 | STRING | 15 |
| 지점코드 | STRING | 15 |
| 센터코드 | STRING | 15 |
| 팀코드 | STRING | 15 |
| 사원코드 | STRING | 15 |

### `ds_list` (26 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 15 |
| 사원명 | STRING | 40 |
| 계약일자 | STRING | 10 |
| 보험사명 | STRING | 40 |
| 증권번호 | STRING | 50 |
| 상품종류 | STRING | 20 |
| 보종 | STRING | 20 |
| 납입방법 | STRING | 20 |
| 상품명 | STRING | 100 |
| 차량번호 | STRING | 50 |
| 계약자 | STRING | 50 |
| 피보험자 | STRING | 50 |
| 보험료 | INT | 11 |
| 환산보험료 | INT | 11 |
| 납입회차 | INT | 11 |
| 납입구분 | STRING | 20 |
| 영수일자 | STRING | 10 |
| 지급수수료 | INT | 11 |
| 시책금액 | BIGDECIMAL | 20 |
| 팀장수수료 | INT | 11 |
| 지점장수수료 | INT | 11 |
| 본부장수수료 | INT | 11 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |

## UI Components

### Labels (15)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 기간
- `sta_sw`: 사원
- `stc_04`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_02`: 15
- `stc_01`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (2)
- **Edit** (2): edt_SawonCd, edt_SawonNm

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 계약일자 | 계약일자 |  |
| 3 | 보험사명 | 보험사명 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 상품종류 | 상품종류 |  |
| 6 | 보종 | 보종 |  |
| 7 | 납입방법 | 납입방법 |  |
| 8 | 상품명 | 상품명 |  |
| 9 | 차량번호 | 차량번호 |  |
| 10 | 계약자 | 계약자 |  |
| 11 | 피보험자 | 피보험자 |  |
| 12 | 보험료 | 보험료 |  |
| 13 | 환산보험료 | 환산보험료 |  |
| 14 | 납입회차 | 납입회차 |  |
| 15 | 납입구분 | 납입구분 |  |
| 16 | 영수일자 | 영수일자 |  |
| 17 | 지급수수료 | 지급수수료 |  |
| 18 | 시책금액 | 시책금액 |  |
| 19 | 팀장수수료 | 팀장수수료 |  |
| 20 | 지점장수수료 | 지점장수수료 |  |
| 21 | 본부장수수료 | 본부장수수료 |  |
| 22 | 본부명 | 본부명 |  |
| 23 | 지점명 | 지점명 |  |
| 24 | 센터(팀)명 | 센터명 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (7)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
