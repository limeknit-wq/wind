# Pay\PayContractUploadOrgF.xfdl

## API Calls (2)

**1. line 80** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_payContract=ds_output

**2. line 267** — callback: `fn_afterSave`
- args: `"본부코드i="+fv_userBbCd`

## DTOs (Datasets)

### `ds_in_del` (2 cols)

| Column | Type | Size |
|---|---|---|
| 마감월 | STRING | 8 |
| 본부코드 | STRING | 15 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 마감월 | STRING | 8 |
| 검색구분 | STRING | 4 |
| 사업단코드 | STRING | 20 |
| 보험사코드 | STRING | 15 |

### `ds_payContract` (30 cols)

| Column | Type | Size |
|---|---|---|
| 마감월 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 상품명 | STRING | 256 |
| 상품종류 | STRING | 256 |
| 보종 | STRING | 256 |
| 계약상태 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 수납상태 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 차량번호 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 영수일자 | STRING | 256 |
| 납입구분 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입회차 | INT | 256 |
| 보험료 | BIGDECIMAL | 256 |
| 환산보험료 | BIGDECIMAL | 256 |
| 초회수수료 | BIGDECIMAL | 256 |
| 유지수수료 | BIGDECIMAL | 256 |
| 환수수수료 | BIGDECIMAL | 256 |
| 일반성과 | BIGDECIMAL | 256 |
| 자동차비례 | BIGDECIMAL | 256 |
| 자동차성과 | BIGDECIMAL | 256 |
| 자동차지급율 | BIGDECIMAL | 256 |
| 시책금액 | BIGDECIMAL | 256 |

### `ds_upstate` (2 cols)

| Column | Type | Size |
|---|---|---|
| 건수 | STRING | 256 |
| 메세지 | STRING | 256 |

## UI Components

### Labels (12)
- `stc_35`: 10
- `stc_18`: 20
- `stc_05`: 10
- `sta_wonsusa00`: 업적년월
- `stc_00`: 15
- `sta_wonsusa01`: 사업단
- `stc_02`: 15
- `stc_06`: 15
- `stc_03`: 15
- `stc_40`: 15
- `stc_02`: 3
- `st_cnt`: 오류건수 : 0 건 / 조회건수 : 0 건

### Input Controls (1)
- **Edit** (1): edt_deptNm

### Grid Columns

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | NM_CODE |  |
|  | 보험사코드 | CD_CODE |  |

**`grid_exSample` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 보험사코드 | 보험사코드 |  |
| 4 | 보험사명 | 보험사명 |  |
| 5 | 증권번호 | 증권번호 |  |
| 6 | 상품명 | 상품명 |  |
| 7 | 상품종류 | 상품종류 |  |
| 8 | 보종 | 보종 |  |
| 9 | 계약상태 | 계약상태 |  |
| 10 | 납입기간 | 납입기간 |  |
| 11 | 수납상태 | 수납상태 |  |
| 12 | 계약자 | 계약자 |  |
| 13 | 피보험자 | 피보험자 |  |
| 14 | 차량번호 | 차량번호 |  |
| 15 | 계약일자 | 계약일자 |  |
| 16 | 영수일자 | 영수일자 |  |
| 17 | 계약구분 | 납입구분 |  |
| 18 | 납입방법 | 납입방법 |  |
| 19 | 납입회차 | 납입회차 |  |
| 20 | 보험료 | 보험료 |  |
| 21 | 환산보험료 | 환산보험료 |  |
| 22 | 초회수수료 | 초회수수료 |  |
| 23 | 유지수수수료 | 유지수수료 |  |
| 24 | 환수수수료 | 환수수수료 |  |
| 25 | 일반성과 | 일반성과 |  |
| 26 | 자동차비례 | 자동차비례 |  |
| 27 | 자동차성과 | 자동차성과 |  |
|  | 마감월 | 마감월 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 보험사코드 | 보험사코드 |  |
| 4 | 보험사명 | 보험사명 |  |
| 5 | 증권번호 | 증권번호 |  |
| 6 | 상품명 | 상품명 |  |
| 7 | 상품종류 | 상품종류 |  |
| 8 | 보종 | 보종 |  |
| 9 | 계약상태 | 계약상태 |  |
| 10 | 납입기간 | 납입기간 |  |
| 11 | 수납상태 | 수납상태 |  |
| 12 | 계약자 | 계약자 |  |
| 13 | 피보험자 | 피보험자 |  |
| 14 | 차량번호 | 차량번호 |  |
| 15 | 계약일자 | 계약일자 |  |
| 16 | 영수일자 | 영수일자 |  |
| 17 | 계약구분 | 납입구분 |  |
| 18 | 납입방법 | 납입방법 |  |
| 19 | 납입회차 | 납입회차 |  |
| 20 | 보험료 | 보험료 |  |
| 21 | 환산보험료 | 환산보험료 |  |
| 22 | 모집수수료 | 초회수수료 |  |
| 23 | 계약관리수수료 | 유지수수료 |  |
| 24 | 환수수수료 | 환수수수료 |  |
| 25 | 일반성과 | 일반성과 |  |
| 26 | 자동차비례 | 자동차비례 |  |
| 27 | 자동차성과 | 자동차성과 |  |
|  | 마감월 | 마감월 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_ExcelUP`: **엑셀자료 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[range]** `ds_payContract.findRowExpr("comSys.transNullToEmpty(보험사코드) == ''") > -1` → 보험사코드는 필수값 입니다.
- **[range]** `fRow > -1` → 선택한 업적년월만 저장이 가능합니다.
