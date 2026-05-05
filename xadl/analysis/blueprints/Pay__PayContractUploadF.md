# Pay\PayContractUploadF.xfdl

## API Calls (3)

**1. line 87** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_payContract=ds_output

**2. line 161** — callback: `fn_afterSave`
- inDatasets: ds_in_del=ds_in_del

**3. line 325** — callback: `fn_afterSave`
- args: `"구분i="+fv_upGbn+" 본부코드="+fv_userBbCd`

## DTOs (Datasets)

### `ds_exSample` (12 cols)

| Column | Type | Size |
|---|---|---|
| 마감월 | STRING | 256 |
| 구분 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 회차 | STRING | 256 |
| 보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 상품보종 | STRING | 256 |

### `ds_in_del` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분d | STRING | 256 |
| 삭제월 | STRING | 8 |
| 본부코드d | STRING | 20 |
| 보험사코드d | STRING | 256 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 마감월 | STRING | 8 |
| 검색구분 | STRING | 4 |
| 본부코드 | STRING | 20 |
| 지사코드 | STRING | 20 |
| 지점코드 | STRING | 20 |
| 팀코드 | STRING | 20 |
| 보험사코드 | STRING | 15 |

### `ds_payContract` (19 cols)

| Column | Type | Size |
|---|---|---|
| 마감월 | STRING | 256 |
| 구분 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 상품명 | STRING | 256 |
| 계약자 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 회차 | STRING | 256 |
| 보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 상품보종 | STRING | 256 |
| 환수수수료 | STRING | 256 |
| 수납구분 | STRING | 256 |
| 계약구분 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납기 | STRING | 256 |

### `ds_upstate` (2 cols)

| Column | Type | Size |
|---|---|---|
| 건수 | STRING | 256 |
| 메세지 | STRING | 256 |

## UI Components

### Labels (15)
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `stc_04`: 15
- `stc_05`: 10
- `sta_wonsusa`: 보험사
- `sta_wonsusa00`: 업적년월
- `stc_00`: 15
- `stc_03`: 15
- `sta_wonsusa01`: 영업조직
- `stc_02`: 15
- `stc_06`: 15
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_02`: 3

### Input Controls (2)
- **Edit** (1): edt_deptNm
- **Combo** (1): cbo_WSS

### Grid Columns

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 보험사명 | NM_CODE |  |
|  | 보험사코드 | CD_CODE |  |

**`grid_exSample` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 구분 | 구분 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 보험사코드 | 보험사코드 |  |
| 5 | 보험사명 | 보험사명 |  |
| 6 | 증권번호 | 증권번호 |  |
| 7 | 계약일자 | 계약일자 |  |
| 8 | 회차 | 회차 |  |
| 9 | 보험료 | 보험료 |  |
| 10 | 환산보험료 | 환산보험료 |  |
| 11 | 상품보종 | 상품보종 |  |
| 12 | 환수수수료 |  |  |
| 13 | 수납구분 |  |  |
|  | 마감월 | 마감월 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 구분 | 구분 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 계약자 | 계약자 |  |
| 5 | 보험사코드 | 보험사코드 |  |
| 6 | 보험사명 | 보험사명 |  |
| 7 | 증권번호 | 증권번호 |  |
| 8 | 상품명 | 상품명 |  |
| 9 | 계약일자 | 계약일자 |  |
| 10 | 회차 | 회차 |  |
| 11 | 보험료 | 보험료 |  |
| 12 | 환산보험료 | 환산보험료 |  |
| 13 | 상품보종 | 상품보종 |  |
| 14 | 환수수수료 | 환수수수료 |  |
| 15 | 수납구분 | 수납구분 |  |
| 16 | 계약구분 | 계약구분 |  |
| 17 | 납입방법 | 납입방법 |  |
| 18 | 납기 | 납기 |  |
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

- **[range]** `fRow > -1` → 선택한 보험사만 저장이 가능합니다.
- **[range]** `ds_payContract.findRowExpr("comSys.transNullToEmpty(보험사코드) == ''") > -1` → 보험사코드는 필수값 입니다.
