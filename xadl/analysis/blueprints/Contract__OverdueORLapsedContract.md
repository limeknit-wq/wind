# Contract\OverdueORLapsedContract.xfdl

## API Calls (2)

**1. line 93** — callback: `fn_afterGoodsKind`
- outDatasets: ds_goodsKind=ds_out_gkind

**2. line 152** — callback: `fn_afterSearch`
- inDatasets: ds_input_OLC=ds_input_OLC
- outDatasets: ds_list=ds_output_OLC

## DTOs (Datasets)

### `ds_goodsKind` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_input_OLC` (15 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 수납상태 | STRING | 20 |
| 사원코드 | STRING | 10 |
| 기준년월 | STRING | 10 |
| 증권번호 | STRING | 30 |
| 계약년월시작 | STRING | 8 |
| 계약년월종료 | STRING | 8 |
| 최종납입월도시작 | STRING | 8 |
| 최종납입월도종료 | STRING | 8 |
| 계약자명 | STRING | 20 |
| 피보험자명 | STRING | 20 |
| 상품종류 | STRING | 256 |
| 시작회차 | STRING | 256 |
| 종료회차 | STRING | 256 |

### `ds_list` (28 cols)

| Column | Type | Size |
|---|---|---|
| 수납상태 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 30 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 수금사원코드 | STRING | 10 |
| 수금사원명 | STRING | 30 |
| 증권번호 | STRING | 20 |
| 계약일자 | STRING | 8 |
| 상품명 | STRING | 200 |
| 계약자명 | STRING | 80 |
| 원보험료 | BIGDECIMAL | 20 |
| 최종납입월도 | STRING | 8 |
| 최종납입회차 | INT | 22 |
| 납입기간 | STRING | 50 |
| 보험기간 | STRING | 50 |
| 위촉차월수 | INT | 5 |
| 위촉일자 | STRING | 8 |
| 공유율 | STRING | 5 |
| 계약상태명 | STRING | 50 |
| 주피보험자명 | STRING | 80 |
| 모집사원코드 | STRING | 10 |
| 모집사원명 | STRING | 30 |
| 보종명 | STRING | 256 |
| 납입주기 | STRING | 256 |
| 사업단명 | STRING | 256 |

### `ds_list_csv` (26 cols)

| Column | Type | Size |
|---|---|---|
| 수납상태 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 30 |
| 본부명 | STRING | 50 |
| 지사명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 팀명 | STRING | 50 |
| 수금사원코드 | STRING | 10 |
| 수금사원명 | STRING | 30 |
| 증권번호 | STRING | 20 |
| 계약일자 | STRING | 8 |
| 상품명 | STRING | 200 |
| 계약자명 | STRING | 80 |
| 원보험료 | BIGDECIMAL | 20 |
| 최종납입월도 | STRING | 8 |
| 최종납입회차 | INT | 22 |
| 납입기간 | STRING | 50 |
| 보험기간 | STRING | 50 |
| 위촉차월수 | INT | 5 |
| 위촉일자 | STRING | 8 |
| 공유율 | STRING | 5 |
| 계약상태명 | STRING | 50 |
| 주피보험자명 | STRING | 80 |
| 모집사원코드 | STRING | 10 |
| 모집사원명 | STRING | 30 |
| 보종명 | STRING | 256 |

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

### Labels (45)
- `stc_00`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15
- `sta_ynRetire02`: 납입횟수
- `stc_09`: 20
- `stc_35`: 10
- `stc_03`: 15
- `stc_06`: 10
- `stc_04`: 5
- `stc_07`: 20
- `sta_dept`: 조직
- `stc_00`: 15
- `sta_date00`: 수납상태
- `sta_date`: 보험사
- `sta_date01`: 증권번호
- `stc_01`: 15
- `stc_02`: 15
- `sta_date02`: 수금사원코드
- `stc_08`: 15
- `stc_10`: 15
- `sta_date03`: 계약년월
- `stc_11`: 15
- `stc_13`: 15
- `stc_14`: 5
- `stc_15`: 15
- `stc_16`: 20
- `sta_date04`: 계약년월
- `stc_17`: 15
- `sta_date05`: 계약자
- `stc_18`: 15
- `stc_19`: 15
- `sta_date06`: 피보험자
- `stc_20`: 15
- `stc_21`: 15
- `stc_22`: 5
- `stc_12`: 20
- `stc_23`: 15
- `stc_24`: 15
- `stc_25`: 15
- `Static00`: ~
- _... and 5 more_

### Input Controls (12)
- **Edit** (7): edt_FPnm, edt_FPcd, Edit00, edt_NM_contractor, edt_NM_insured, edt_startCnt, edt_endCnt
- **Combo** (4): cbo_insure11, cbo_state, cbo_insure, cbo_bojong
- **Radio** (1): Radio00

### Combo/Radio Options
- **cbo_state** (Combo): 연체=연체 | 실효예정=실효예정 | 실효=실효
- **cbo_insure** (Combo): - 전체 - | T=사용 | F=미사용
- **Radio00** (Radio): 전체 | L=생보 | N=손보

### UI ↔ Dataset Bindings (3)
- `div_search.edt_FPnm.value` ↔ `ds_info.사원명`
- `div_search.edt_FPcd.value` ↔ `ds_info.사원코드`
- `div_search.Edit00.value` ↔ `ds_input_OLC.증권번호`

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 수금인정보 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 센터(팀) | 센터명 |  |
| 5 | 팀 | 팀명 |  |
| 6 | 사원
 코드 | 수금사원코드 |  |
| 7 | 사원명 | 수금사원명 |  |
| 8 | 계약
 상태 | 계약상태명 |  |
| 9 | 수납
 상태 | 수납상태 |  |
| 10 | 보험사 | 보험사명 |  |
| 11 | 증권번호 | 증권번호 |  |
| 12 | 계약일자 | 계약일자 |  |
| 13 | 상품명 | 상품명 |  |
| 14 | 납입주기 | 납입주기 |  |
| 15 | 계약자 | 계약자명 |  |
| 16 | 피보험자 | 주피보험자명 |  |
| 17 | 보험료 | 원보험료 |  |
| 18 | 최종
 납입월분 | 최종납입월도 | yyyy-MM |
| 19 | 최종
 납입
 회차 | 최종납입회차 |  |
| 20 | 납입
 기간 | 납입기간 |  |
| 21 | 보험
 기간 | 보험기간 |  |
|  | No |  |  |

### Buttons (9)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button02`: **리스트 출력** → `div_search_Button00_onclick`
- `Button01`: **엑셀2** → `div_search_Button01_onclick`
- `Button03`: **CSV** → `div_search_Button03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
