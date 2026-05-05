# Contract\CollectionList.xfdl

## API Calls (2)

**1. line 109** — callback: ``
- args: `MOD=B`
- outDatasets: ds_insureCD=ds_output

**2. line 175** — callback: `fn_afterSearch`
- inDatasets: ds_input_cl=ds_input
- outDatasets: ds_LastEdit=ds_output_cl_1", ds_list=ds_output_cl_2

## DTOs (Datasets)

### `ds_LastEdit` (1 cols)

| Column | Type | Size |
|---|---|---|
| 최종수정일 | STRING | 256 |

### `ds_input` (16 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 관리구분 | STRING | 2 |
| 업적년월 | STRING | 12 |
| 보험사코드 | STRING | 20 |
| 계약자명 | STRING | 60 |
| 증권번호 | STRING | 40 |
| 수금사원코드 | STRING | 20 |
| 관리사원코드 | STRING | 20 |
| 최종월도 | STRING | 12 |
| 계약상태 | STRING | 20 |
| 연체구분 | STRING | 20 |
| 수금상태 | STRING | 20 |
| 시작회차 | STRING | 20 |
| 종료회차 | STRING | 20 |
| 매칭여부 | STRING | 2 |
| 피보험자명 | STRING | 60 |

### `ds_insureCD` (4 cols)

| Column | Type | Size |
|---|---|---|
| ISRCORPCD | STRING | 256 |
| ISRCORPNM | STRING | 256 |
| NO_SORT | STRING | 256 |
| YN_USE | STRING | 256 |

### `ds_list` (34 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 보험사코드 | STRING | 50 |
| 증권번호 | STRING | 20 |
| 납입회차 | INT | 11 |
| 도래회차 | INT | 11 |
| 수금반영일자 | STRING | 8 |
| 관리_점포명 | STRING | 50 |
| 관리인사번 | STRING | 10 |
| 관리인사원명 | STRING | 30 |
| 모집_점포명 | STRING | 50 |
| 모집인사용인 | STRING | 20 |
| 모집인사번 | STRING | 10 |
| 모집인사원명 | STRING | 30 |
| 수금_점포명 | STRING | 50 |
| 수금인사용인 | STRING | 20 |
| 수금인사원코드 | STRING | 10 |
| 수금인사원명 | STRING | 30 |
| 계약자명 | STRING | 50 |
| 보험료 | BIGDECIMAL | 20 |
| 입금보험료 | BIGDECIMAL | 20 |
| 최종월도 | STRING | 6 |
| 수금상태 | STRING | 50 |
| 계약상태 | STRING | 50 |
| 원수사계약상태 | STRING | 50 |
| 최종입금일 | STRING | 8 |
| 수금방법 | STRING | 10 |
| 계약일자 | STRING | 8 |
| 이체일자 | STRING | 8 |
| 계약자연락처 | STRING | 13 |
| 총환산P | BIGDECIMAL | 20 |
| 수정일자 | STRING | 8 |
| 최종반영처리내용 | STRING | 256 |
| 상품명 | STRING | 256 |
| 주피보험자명 | STRING | 80 |

### `ds_list_csv` (34 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 6 |
| 보험사코드 | STRING | 50 |
| 증권번호 | STRING | 20 |
| 납입회차 | INT | 11 |
| 도래회차 | INT | 11 |
| 수금반영일자 | STRING | 8 |
| 관리_점포명 | STRING | 50 |
| 관리인사번 | STRING | 10 |
| 관리인사원명 | STRING | 30 |
| 모집_점포명 | STRING | 50 |
| 모집인사용인 | STRING | 20 |
| 모집인사번 | STRING | 10 |
| 모집인사원명 | STRING | 30 |
| 수금_점포명 | STRING | 50 |
| 수금인사용인 | STRING | 20 |
| 수금인사원코드 | STRING | 10 |
| 수금인사원명 | STRING | 30 |
| 계약자명 | STRING | 50 |
| 보험료 | BIGDECIMAL | 20 |
| 입금보험료 | BIGDECIMAL | 20 |
| 최종월도 | STRING | 6 |
| 수금상태 | STRING | 50 |
| 계약상태 | STRING | 50 |
| 원수사계약상태 | STRING | 50 |
| 최종입금일 | STRING | 8 |
| 수금방법 | STRING | 10 |
| 계약일자 | STRING | 8 |
| 이체일자 | STRING | 8 |
| 계약자연락처 | STRING | 13 |
| 총환산P | BIGDECIMAL | 20 |
| 수정일자 | STRING | 8 |
| 최종반영처리내용 | STRING | 256 |
| 상품명 | STRING | 256 |
| 주피보험자명 | STRING | 80 |

### `innerdataset` (8 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (48)
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_collectFP`: 수금인
- `stc_03`: 5
- `stc_10`: 15
- `stc_23`: 5
- `sta_insureNum`: 증권번호
- `stc_01`: 15
- `stc_02`: 15
- `sta_ynRetire01`: 최종납입월분
- `stc_06`: 15
- `sta_insureNum00`: 계약상태
- `stc_07`: 15
- `stc_08`: 15
- `sta_collectFP00`: 모집인
- `stc_12`: 15
- `stc_13`: 15
- `stc_17`: 5
- `stc_24`: 15
- `stc_25`: 15
- `sta_ynRetire02`: 납입횟수
- `stc_26`: 15
- `Static00`: ~
- `stc_29`: 15
- `sta_insure`: 보험사
- `stc_05`: 15
- `sta_collectFP02`: 계약자
- `stc_19`: 15
- `stc_20`: 15
- `stc_18`: 15
- `stc_16`: 15
- `sta_collectFP01`: 관리구분
- `stc_27`: 15
- `sta_insureNum01`: 피보험자
- `sta_ynRetire00`: 최종월도
- `stc_04`: 20
- _... and 8 more_

### Input Controls (16)
- **Edit** (10): edt_collectFP_nm, edt_collectFP_cd, edt_insureNum, edt_insureNum00, edt_collectFP_nm00, edt_collectFP_cd00, Edit00, Edit01, edt_insureNum01, Edit00
- **Combo** (3): cbo_insure11, Combo00, cbo_insure
- **Radio** (3): Radio01, rdo_match, Radio00

### Combo/Radio Options
- **Radio01** (Radio): O=모집인기준 | S=수금인기준
- **rdo_match** (Radio): 전체 | N=매칭 | Y=비매칭
- **Radio00** (Radio): 전체 | L=생보 | N=손보

### UI ↔ Dataset Bindings (1)
- `Edit00.value` ↔ `ds_LastEdit.최종수정일`

### Grid Columns

**`grd_payList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 최종납입월분 | 최종월도 | yyyy-MM |
| 2 | 최종납입
 횟수 | 납입회차 |  |
| 3 | 보험사 | 보험사코드 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 계약자 | 계약자명 |  |
| 6 | 피보험자 | 주피보험자명 |  |
| 7 | 상품명 | 상품명 |  |
| 8 | 보험료 | 보험료 |  |
| 9 | 입금보험료 | 입금보험료 |  |
| 10 | 최종입금일 | 최종입금일 |  |
| 11 | 계약일자 | 계약일자 |  |
| 12 | 계약
 상태 | 계약상태 |  |
| 13 | 수금
 상태 | 수금상태 |  |
| 14 | 수금
 방법 | 수금방법 |  |
| 15 | 이체
 일자 | 이체일자 |  |
| 16 | 수금인 | 수금_점포명 |  |
| 16 | 소속 | 수금_점포명 |  |
| 17 | 팀 | 수금_팀명 |  |
| 18 | FP코드 | 수금인사용인 |  |
| 19 | 사번 | 수금인사원코드 |  |
| 20 | 성명 | 수금인사원명 |  |
| 21 | 모집인 | 모집_점포명 |  |
| 21 | 소속 | 모집_점포명 |  |
| 22 | 사번 | 모집인사번 |  |
| 23 | 성명 | 모집인사원명 |  |
| 24 | 최종작업일 | 수정일자 |  |
| 25 | 수금인 |  |  |
|  | NO |  |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initCollectFP`: **..** → `btn_FPSearch`
- `btn_initCollectFP00`: **..** → `btn_FPSearch`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `Button03`: **CSV** → `div_search_Button03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
